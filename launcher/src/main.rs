#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]
//! CLANNAD 中文语音启动器
//!
//! 一个窗口做三件事：显示当前语言、切换语言（写回游戏设置，游戏内也能热切）、
//! 带参数启动 `clannad-remake.exe`。语音包本身放在上游约定的
//! `assets/audio/voice-<id>.ogg`，所以就算不打补丁、用官方 exe，中文也照样生效；
//! 这个启动器只负责“选语言”和“少一次手动找目录”。

use std::ffi::c_void;
use std::ffi::OsStr;
use std::os::windows::ffi::OsStrExt;
use std::os::windows::fs::MetadataExt;
use std::path::{Path, PathBuf};
use std::ptr;
use std::sync::{Mutex, OnceLock};

use windows_sys::Win32::Foundation::{HWND, LPARAM, LRESULT, RECT, WPARAM};
use windows_sys::Win32::Graphics::Gdi::{
    BeginPaint, BitBlt, CreateCompatibleBitmap, CreateCompatibleDC, CreateFontW, CreatePen,
    CreateSolidBrush, DeleteDC, DeleteObject, DrawTextW, EndPaint, FillRect, GetDC, GetDeviceCaps,
    InvalidateRect, ReleaseDC, RoundRect, SelectObject, SetBkMode, SetTextColor, UpdateWindow, HDC,
    PAINTSTRUCT,
};
use windows_sys::Win32::System::LibraryLoader::GetModuleHandleW;
use windows_sys::Win32::System::Registry::{RegGetValueW, HKEY_CURRENT_USER};
use windows_sys::Win32::System::Threading::{CreateProcessW, PROCESS_INFORMATION, STARTUPINFOW};
use windows_sys::Win32::UI::Shell::{DragAcceptFiles, DragFinish, DragQueryFileW};
use windows_sys::Win32::UI::WindowsAndMessaging::{
    CreateWindowExW, DefWindowProcW, DispatchMessageW, DrawIconEx, GetClientRect, GetMessageW,
    LoadCursorW, LoadImageW, MessageBoxW, PostQuitMessage, RegisterClassW, SetProcessDPIAware,
    ShowWindow, TranslateMessage, HICON, MSG, WNDCLASSW,
};

const WM_CREATE: u32 = 0x0001;
const WM_DESTROY: u32 = 0x0002;
const WM_PAINT: u32 = 0x000F;
const WM_ERASEBKGND: u32 = 0x0014;
const WM_LBUTTONDOWN: u32 = 0x0201;
const WM_DROPFILES: u32 = 0x0233;

const DT_SINGLELINE: u32 = 0x0020;
const DT_VCENTER: u32 = 0x0004;
const DT_CENTER: u32 = 0x0001;
const DT_LEFT: u32 = 0x0000;

const WIN_W: f32 = 620.0;
const WIN_H: f32 = 404.0;

fn rgb(r: u32, g: u32, b: u32) -> u32 {
    (b << 16) | (g << 8) | r
}

fn c_bg() -> u32 { rgb(0x12, 0x14, 0x1B) }
fn c_card() -> u32 { rgb(0x1A, 0x1D, 0x27) }
fn c_card2() -> u32 { rgb(0x25, 0x2A, 0x36) }
fn c_text() -> u32 { rgb(0xEA, 0xEA, 0xF0) }
fn c_muted() -> u32 { rgb(0x8B, 0x93, 0xA6) }
fn c_dim() -> u32 { rgb(0x63, 0x6A, 0x7B) }
fn c_accent() -> u32 { rgb(0xD0, 0x7A, 0x8C) }
fn c_on_accent() -> u32 { rgb(0x1A, 0x1D, 0x27) }

struct State {
    game_dir: String,
    chinese: bool,
    steam: bool,
    scale: f32,
    icon: isize,
}

static STATE: Mutex<State> = Mutex::new(State {
    game_dir: String::new(),
    chinese: true,
    steam: false,
    scale: 1.0,
    icon: 0,
});

struct Fonts {
    title: isize,
    sub: isize,
    label: isize,
    pill: isize,
    play: isize,
    small: isize,
    note: isize,
}

static FONTS: OnceLock<Fonts> = OnceLock::new();

fn wide(s: &str) -> Vec<u16> {
    OsStr::new(s).encode_wide().chain(std::iter::once(0)).collect()
}

unsafe fn font(height: f32, weight: i32, face: &str) -> isize {
    let name = wide(face);
    CreateFontW(
        height.round() as i32,
        0,
        0,
        0,
        weight,
        0,
        0,
        0,
        1,
        0,
        0,
        5,
        0,
        name.as_ptr(),
    ) as isize
}

fn fonts(scale: f32) -> &'static Fonts {
    FONTS.get_or_init(|| unsafe {
        Fonts {
            title: font(-32.0 * scale, 700, "Microsoft YaHei UI"),
            sub: font(-14.0 * scale, 400, "Microsoft YaHei UI"),
            label: font(-16.0 * scale, 600, "Microsoft YaHei UI"),
            pill: font(-16.0 * scale, 600, "Microsoft YaHei UI"),
            play: font(-19.0 * scale, 700, "Microsoft YaHei UI"),
            small: font(-13.0 * scale, 400, "Microsoft YaHei UI"),
            note: font(-12.0 * scale, 400, "Microsoft YaHei UI"),
        }
    })
}

// ---------------------------------------------------------------- 配置与探测

fn exe_dir() -> PathBuf {
    std::env::current_exe()
        .ok()
        .and_then(|p| p.parent().map(Path::to_path_buf))
        .unwrap_or_default()
}

fn config_path() -> PathBuf {
    exe_dir().join("launcher.json")
}

fn load_config() -> (String, bool) {
    let text = std::fs::read_to_string(config_path()).unwrap_or_default();
    let value: serde_json::Value = serde_json::from_str(&text).unwrap_or(serde_json::Value::Null);
    let dir = value
        .get("game_dir")
        .and_then(|v| v.as_str())
        .unwrap_or("")
        .to_string();
    let chinese = value.get("chinese").and_then(|v| v.as_bool()).unwrap_or(true);
    (dir, chinese)
}

fn save_config(dir: &str, chinese: bool) {
    let value = serde_json::json!({ "game_dir": dir, "chinese": chinese });
    let _ = std::fs::write(config_path(), value.to_string());
}

fn settings_path() -> Option<PathBuf> {
    let local = std::env::var("LOCALAPPDATA").ok()?;
    Some(
        PathBuf::from(local)
            .join("springhill")
            .join("clannad-remake")
            .join("data")
            .join("saves")
            .join("settings.json"),
    )
}

/// 把语言写回游戏自己的设置文件，这样启动器与游戏内设置页永远一致。
fn write_language(chinese: bool) {
    let Some(path) = settings_path() else { return };
    if !path.exists() {
        return; // 首次运行交给游戏自己生成，默认就是汉语
    }
    let Ok(text) = std::fs::read_to_string(&path) else { return };
    let Ok(mut value) = serde_json::from_str::<serde_json::Value>(&text) else { return };
    if !value.is_object() {
        return;
    }
    let Some(object) = value.as_object_mut() else { return };
    let audio = object
        .entry("audio")
        .or_insert_with(|| serde_json::json!({}));
    if let Some(audio) = audio.as_object_mut() {
        audio.insert(
            "voice_language".into(),
            serde_json::Value::String(if chinese { "chinese" } else { "japanese" }.into()),
        );
    }
    let _ = std::fs::write(&path, serde_json::to_string_pretty(&value).unwrap_or(text));
}

fn has_engine(dir: &Path) -> bool {
    dir.join("SiglusEngine_Steam.exe").is_file()
}

const REPARSE: u32 = 0x400;

fn is_junction(path: &Path) -> bool {
    std::fs::symlink_metadata(path)
        .map(|meta| meta.file_attributes() & REPARSE != 0)
        .unwrap_or(false)
}

/// Point `koe` at the Chinese bank or the Japanese backup.
/// A real `koe` directory is never removed; the installer renames that first.
fn path_present(path: &Path) -> bool {
    std::fs::symlink_metadata(path).is_ok()
}

fn select_koe(root: &Path, chinese: bool) -> Result<(), String> {
    archive_names(&root.join(if chinese { "koe.zh" } else { "koe.ja" }))?;
    switch_koe(root, chinese, false)
}

fn switch_koe(root: &Path, chinese: bool, first_install: bool) -> Result<(), String> {
    let koe = root.join("koe");
    let japanese = root.join("koe.ja");
    let target_name = if chinese { "koe.zh" } else { "koe.ja" };
    let target = root.join(target_name);
    if !target.is_dir() {
        return Err(format!("没有找到 {target_name}。请先运行原版语音安装包。"));
    }
    let has_original = koe.is_dir() && !is_junction(&koe);
    let new_backup = first_install && has_original && !path_present(&japanese);
    if !new_backup && (!japanese.is_dir() || is_junction(&japanese)) {
        return Err("没有找到可用的日语备份 koe.ja。".into());
    }
    if path_present(&koe) && !is_junction(&koe) && !new_backup {
        return Err("koe 是普通文件或目录。为保留原版数据，未切换语音。".into());
    }
    let pid = std::process::id();
    let next_name = format!("koe.link-next-{pid}");
    let next = root.join(&next_name);
    let previous_link = root.join(format!("koe.link-previous-{pid}"));
    if path_present(&next) || path_present(&previous_link) {
        return Err("发现尚未处理的语音联接。当前语音保持原状。".into());
    }
    let status = std::process::Command::new("cmd")
        .args(["/d", "/c", "mklink", "/J", &next_name, target_name])
        .current_dir(root)
        .status()
        .map_err(|error| format!("无法创建语音目录联接：{error}"))?;
    if !status.success() {
        return Err("创建 koe 目录联接失败。请关闭游戏后重试，必要时用管理员身份运行。".into());
    }
    let previous = if new_backup { &japanese } else { &previous_link };
    let had_active = path_present(&koe);
    if had_active {
        if let Err(error) = std::fs::rename(&koe, previous) {
            let _ = std::fs::remove_dir(&next);
            return Err(format!("无法暂存正在使用的语音目录：{error}"));
        }
    }
    if let Err(error) = std::fs::rename(&next, &koe) {
        let _ = std::fs::remove_dir(&next);
        if had_active {
            if let Err(rollback) = std::fs::rename(previous, &koe) {
                return Err(format!("切换失败：{error}。原语音保存在 {}，自动恢复失败：{rollback}", previous.display()));
            }
        }
        return Err(format!("无法启用新语音联接：{error}"));
    }
    if !new_backup && had_active {
        let _ = std::fs::remove_dir(previous);
    }
    Ok(())
}

fn has_koe(dir: &Path) -> bool {
    std::fs::read_dir(dir.join("koe"))
        .map(|entries| {
            entries.flatten().any(|entry| {
                entry
                    .path()
                    .extension()
                    .is_some_and(|ext| ext.eq_ignore_ascii_case("ovk"))
            })
        })
        .unwrap_or(false)
}

fn steam_path() -> Option<String> {
    unsafe {
        let sub = wide("Software\\Valve\\Steam");
        let name = wide("SteamPath");
        let mut buf = [0u16; 1024];
        let mut size = (buf.len() * 2) as u32;
        let status = RegGetValueW(
            HKEY_CURRENT_USER,
            sub.as_ptr(),
            name.as_ptr(),
            0x0000_0002, // RRF_RT_REG_SZ
            ptr::null_mut(),
            buf.as_mut_ptr() as *mut c_void,
            &mut size,
        );
        if status != 0 {
            return None;
        }
        let len = (size as usize / 2).min(buf.len());
        let end = buf[..len].iter().position(|&c| c == 0).unwrap_or(len);
        Some(String::from_utf16_lossy(&buf[..end]))
    }
}

fn detect_game_dir() -> Option<String> {
    for drive in ['C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'] {
        for sub in [
            "SteamLibrary",
            "Program Files (x86)\\Steam",
            "Program Files\\Steam",
            "Steam",
        ] {
            let candidate = PathBuf::from(format!("{drive}:\\"))
                .join(sub)
                .join("steamapps")
                .join("common")
                .join("CLANNAD");
            if has_koe(&candidate) {
                return Some(candidate.display().to_string());
            }
        }
    }
    if let Some(steam) = steam_path() {
        let candidate = Path::new(&steam)
            .join("steamapps")
            .join("common")
            .join("CLANNAD");
        if has_koe(&candidate) {
            return Some(candidate.display().to_string());
        }
    }
    None
}

// ---------------------------------------------------------------- 绘制

unsafe fn fill(hdc: HDC, rect: &RECT, color: u32) {
    let brush = CreateSolidBrush(color);
    FillRect(hdc, rect, brush);
    DeleteObject(brush);
}

unsafe fn round_rect(hdc: HDC, rect: RECT, radius: i32, color: u32) {
    let brush = CreateSolidBrush(color);
    let pen = CreatePen(8, 0, 0); // PS_NULL
    let old_brush = SelectObject(hdc, brush);
    let old_pen = SelectObject(hdc, pen);
    RoundRect(hdc, rect.left, rect.top, rect.right, rect.bottom, radius, radius);
    SelectObject(hdc, old_brush);
    SelectObject(hdc, old_pen);
    DeleteObject(brush);
    DeleteObject(pen);
}

unsafe fn text(hdc: HDC, s: &str, rect: RECT, font: isize, color: u32, flags: u32) {
    let old = SelectObject(hdc, font as *mut c_void);
    SetBkMode(hdc, 1); // TRANSPARENT
    SetTextColor(hdc, color);
    let mut area = rect;
    let mut buf = wide(s);
    DrawTextW(hdc, buf.as_mut_ptr(), -1, &mut area, flags);
    SelectObject(hdc, old);
}

fn rect(x: f32, y: f32, w: f32, h: f32, s: f32) -> RECT {
    RECT {
        left: (x * s).round() as i32,
        top: (y * s).round() as i32,
        right: ((x + w) * s).round() as i32,
        bottom: ((y + h) * s).round() as i32,
    }
}

struct Layout {
    ja: RECT,
    zh: RECT,
    play: RECT,
}

fn layout(s: f32) -> Layout {
    Layout {
        ja: rect(40.0, 150.0, 112.0, 44.0, s),
        zh: rect(162.0, 150.0, 112.0, 44.0, s),
        play: rect(20.0, 244.0, 252.0, 58.0, s),
    }
}

fn inside(rect: &RECT, x: i32, y: i32) -> bool {
    x >= rect.left && x < rect.right && y >= rect.top && y < rect.bottom
}

unsafe fn draw(hdc: HDC) {
    let (scale, chinese, dir, icon, steam) = {
        let state = STATE.lock().unwrap();
        (
            state.scale,
            state.chinese,
            state.game_dir.clone(),
            state.icon,
            state.steam,
        )
    };
    let s = scale;
    let f = fonts(s);
    let lay = layout(s);

    fill(hdc, &rect(0.0, 0.0, WIN_W, WIN_H, s), c_bg());

    if icon != 0 {
        DrawIconEx(
            hdc,
            (28.0 * s) as i32,
            (24.0 * s) as i32,
            icon as HICON,
            (56.0 * s) as i32,
            (56.0 * s) as i32,
            0,
            ptr::null_mut(),
            3, // DI_NORMAL
        );
    }

    text(
        hdc,
        "CLANNAD 中文语音",
        rect(96.0, 18.0, 460.0, 44.0, s),
        f.title,
        c_text(),
        DT_SINGLELINE | DT_VCENTER,
    );
    text(
        hdc,
        if steam {
            "官方中文字幕 · 启动前选择中文或日语原声"
        } else {
            "重制版 · 游戏内可随时切换 · 画面音乐与原作一致"
        },
        rect(96.0, 60.0, 500.0, 24.0, s),
        f.sub,
        c_muted(),
        DT_SINGLELINE | DT_VCENTER,
    );

    round_rect(hdc, rect(20.0, 100.0, 580.0, 124.0, s), (16.0 * s) as i32, c_card());

    text(
        hdc,
        "角色语音",
        rect(40.0, 114.0, 200.0, 26.0, s),
        f.label,
        c_text(),
        DT_SINGLELINE | DT_VCENTER,
    );

    let ja_fill = if chinese { c_card2() } else { c_accent() };
    let ja_text = if chinese { c_muted() } else { c_on_accent() };
    let zh_fill = if chinese { c_accent() } else { c_card2() };
    let zh_text = if chinese { c_on_accent() } else { c_muted() };

    round_rect(hdc, lay.ja, (22.0 * s) as i32, ja_fill);
    text(
        hdc,
        "日语",
        lay.ja,
        f.pill,
        ja_text,
        DT_SINGLELINE | DT_VCENTER | DT_CENTER,
    );
    round_rect(hdc, lay.zh, (22.0 * s) as i32, zh_fill);
    text(
        hdc,
        "汉语",
        lay.zh,
        f.pill,
        zh_text,
        DT_SINGLELINE | DT_VCENTER | DT_CENTER,
    );

    text(
        hdc,
        if steam {
            "下次从这里或 Steam 启动都沿用"
        } else {
            "游戏内设置也能改，不必重启"
        },
        rect(292.0, 158.0, 290.0, 28.0, s),
        f.note,
        c_dim(),
        DT_SINGLELINE | DT_VCENTER | DT_LEFT,
    );

    round_rect(hdc, lay.play, (14.0 * s) as i32, c_accent());
    text(
        hdc,
        "开始游戏",
        lay.play,
        f.play,
        c_on_accent(),
        DT_SINGLELINE | DT_VCENTER | DT_CENTER,
    );

    let status = if dir.is_empty() {
        if steam {
            "未找到游戏目录：请把 Steam 版 CLANNAD 的文件夹拖进这个窗口".to_string()
        } else {
            "未找到原版目录：请把 Steam 版 CLANNAD 的文件夹拖进这个窗口".to_string()
        }
    } else if steam {
        format!("游戏目录：{dir}")
    } else {
        format!("原版目录：{dir}")
    };
    text(
        hdc,
        &status,
        rect(20.0, 316.0, 580.0, 22.0, s),
        f.small,
        if dir.is_empty() { c_accent() } else { c_muted() },
        DT_SINGLELINE | DT_VCENTER,
    );
    text(
        hdc,
        if steam {
            "日语原声留在 koe.ja，中文在 koe.zh。切换只改一个目录联接"
        } else {
            "日语走原版语音档案，中文走旁边的语音文件"
        },
        rect(20.0, 344.0, 580.0, 20.0, s),
        f.note,
        c_dim(),
        DT_SINGLELINE | DT_VCENTER,
    );
    text(
        hdc,
        if steam {
            "Steam 里点开始游戏会用上次选的语言。原版文件不会删除"
        } else {
            "游戏内：设置 → 音频 → 角色语音。存档不受影响"
        },
        rect(20.0, 366.0, 580.0, 20.0, s),
        f.note,
        c_dim(),
        DT_SINGLELINE | DT_VCENTER,
    );
}

unsafe fn paint(hwnd: HWND) {
    let mut ps: PAINTSTRUCT = std::mem::zeroed();
    let hdc = BeginPaint(hwnd, &mut ps);
    let mut client: RECT = std::mem::zeroed();
    GetClientRect(hwnd, &mut client);
    let (w, h) = (client.right, client.bottom);
    let mem = CreateCompatibleDC(hdc);
    let bitmap = CreateCompatibleBitmap(hdc, w, h);
    let old = SelectObject(mem, bitmap);
    draw(mem);
    BitBlt(hdc, 0, 0, w, h, mem, 0, 0, 0x00CC_0020);
    SelectObject(mem, old);
    DeleteObject(bitmap);
    DeleteDC(mem);
    EndPaint(hwnd, &ps);
}

// ---------------------------------------------------------------- 行为

fn show_message(text: &str, caption: &str) {
    unsafe {
        let body = wide(text);
        let title = wide(caption);
        MessageBoxW(ptr::null_mut(), body.as_ptr(), title.as_ptr(), 0x10);
    }
}

fn launch() {
    let (dir, chinese) = {
        let state = STATE.lock().unwrap();
        (state.game_dir.clone(), state.chinese)
    };
    if dir.is_empty() {
        show_message(
            "没有找到原版目录。\n\n把 Steam 版 CLANNAD 的文件夹（里面有 koe 的那个）拖进这个窗口即可。",
            "缺少原版目录",
        );
        return;
    }
    let steam = STATE.lock().unwrap().steam;
    let exe = if steam {
        PathBuf::from(&dir).join("SiglusEngine_Steam.exe")
    } else {
        exe_dir().join("clannad-remake.exe")
    };
    if !exe.exists() {
        show_message(
            if steam {
                "这个目录里没有 SiglusEngine_Steam.exe。"
            } else {
                "同目录下没有 clannad-remake.exe。\n请把这个启动器放在重制版目录里。"
            },
            "找不到游戏程序",
        );
        return;
    }
    if steam {
        if let Err(error) = select_koe(Path::new(&dir), chinese) {
            show_message(&error, "无法切换语音");
            return;
        }
    } else {
        write_language(chinese);
    }
    let mut command = format!("\"{}\"", exe.display());
    if !steam {
        if !chinese {
            command.push_str(" --force-original-audio");
        }
        command.push_str(&format!(" --original-audio \"{dir}\""));
    }
    unsafe {
        let mut line = wide(&command);
        let mut si: STARTUPINFOW = std::mem::zeroed();
        si.cb = std::mem::size_of::<STARTUPINFOW>() as u32;
        let mut pi: PROCESS_INFORMATION = std::mem::zeroed();
        let started = CreateProcessW(
            ptr::null(),
            line.as_mut_ptr(),
            ptr::null(),
            ptr::null(),
            0,
            0,
            ptr::null(),
            ptr::null(),
            &si,
            &mut pi,
        );
        if started == 0 {
            show_message("启动游戏失败，请检查目录是否完整。", "启动失败");
        }
    }
    std::process::exit(0);
}

unsafe fn on_click(hwnd: HWND, x: i32, y: i32) {
    let scale = STATE.lock().unwrap().scale;
    let lay = layout(scale);
    if inside(&lay.ja, x, y) {
        let mut state = STATE.lock().unwrap();
        state.chinese = false;
        let dir = state.game_dir.clone();
        let steam = state.steam;
        drop(state);
        save_config(&dir, false);
        if !steam {
            write_language(false);
        }
        InvalidateRect(hwnd, ptr::null(), 0);
    } else if inside(&lay.zh, x, y) {
        let mut state = STATE.lock().unwrap();
        state.chinese = true;
        let dir = state.game_dir.clone();
        let steam = state.steam;
        drop(state);
        save_config(&dir, true);
        if !steam {
            write_language(true);
        }
        InvalidateRect(hwnd, ptr::null(), 0);
    } else if inside(&lay.play, x, y) {
        launch();
    }
}

unsafe fn on_drop(hwnd: HWND, hdrop: *mut c_void) {
    let count = DragQueryFileW(hdrop as _, 0xFFFF_FFFF, ptr::null_mut(), 0);
    if count == 0 {
        DragFinish(hdrop as _);
        return;
    }
    let mut buf = [0u16; 1024];
    let len = DragQueryFileW(hdrop as _, 0, buf.as_mut_ptr(), buf.len() as u32) as usize;
    DragFinish(hdrop as _);
    let dropped = PathBuf::from(String::from_utf16_lossy(&buf[..len.min(buf.len())]));
    let dir = if dropped.is_dir() {
        dropped
    } else {
        dropped.parent().map(Path::to_path_buf).unwrap_or(dropped)
    };
    if has_engine(&dir) || has_koe(&dir) {
        let mut state = STATE.lock().unwrap();
        state.steam = has_engine(&dir);
        state.game_dir = dir.display().to_string();
        let chinese = state.chinese;
        drop(state);
        save_config(&dir.display().to_string(), chinese);
        InvalidateRect(hwnd, ptr::null(), 0);
    } else {
        show_message(
            "这个文件夹里没有 koe 目录，不像是《CLANNAD》原版。\n请拖入 Steam 安装目录（里面有 koe、g00、bgm 的那个）。",
            "目录不对",
        );
    }
}

unsafe extern "system" fn wndproc(hwnd: HWND, msg: u32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    match msg {
        WM_CREATE => {
            DragAcceptFiles(hwnd, 1);
            0
        }
        WM_PAINT => {
            paint(hwnd);
            0
        }
        WM_ERASEBKGND => 1,
        WM_LBUTTONDOWN => {
            let x = (lparam & 0xFFFF) as i16 as i32;
            let y = ((lparam >> 16) & 0xFFFF) as i16 as i32;
            on_click(hwnd, x, y);
            0
        }
        WM_DROPFILES => {
            on_drop(hwnd, lparam as *mut c_void);
            0
        }
        WM_DESTROY => {
            PostQuitMessage(0);
            0
        }
        _ => DefWindowProcW(hwnd, msg, wparam, lparam),
    }
}

const PAK_LEN: u64 = 3_070_615_433;
const PAK_TAIL: &str = "70bd9471e889f1c19c2ef8ce73f53c2bdc5542cf9e9ebccda0cfe32ddc559195";

fn pak_matches(dir: &Path) -> bool {
    let path = dir.join("standard.pak");
    let Ok(file) = std::fs::File::open(&path) else {
        return false;
    };
    let Ok(meta) = file.metadata() else {
        return false;
    };
    if meta.len() != PAK_LEN {
        return false;
    }
    use std::io::{Read, Seek, SeekFrom};
    let mut file = file;
    if file.seek(SeekFrom::End(-32)).is_err() {
        return false;
    }
    let mut tail = [0u8; 32];
    file.read_exact(&mut tail).is_ok() && hex_of(&tail) == PAK_TAIL
}

fn same_file(left: &Path, right: &Path) -> bool {
    let Ok(left_meta) = std::fs::metadata(left) else {
        return false;
    };
    let Ok(right_meta) = std::fs::metadata(right) else {
        return false;
    };
    if left_meta.len() != right_meta.len() {
        return false;
    }
    let Ok(mut left_file) = std::fs::File::open(left) else {
        return false;
    };
    let Ok(mut right_file) = std::fs::File::open(right) else {
        return false;
    };
    let mut left_buf = vec![0u8; 64 * 1024];
    let mut right_buf = vec![0u8; 64 * 1024];
    loop {
        let Ok(left_n) = read_full(&mut left_file, &mut left_buf) else {
            return false;
        };
        let Ok(right_n) = read_full(&mut right_file, &mut right_buf) else {
            return false;
        };
        if left_n != right_n || left_buf[..left_n] != right_buf[..right_n] {
            return false;
        }
        if left_n == 0 {
            return true;
        }
    }
}

fn read_full(file: &mut std::fs::File, buf: &mut [u8]) -> std::io::Result<usize> {
    use std::io::Read;
    let mut filled = 0;
    while filled < buf.len() {
        match file.read(&mut buf[filled..]) {
            Ok(0) => break,
            Ok(n) => filled += n,
            Err(error) if error.kind() == std::io::ErrorKind::Interrupted => {}
            Err(error) => return Err(error),
        }
    }
    Ok(filled)
}

fn hex_of(bytes: &[u8]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let mut out = String::with_capacity(bytes.len() * 2);
    for byte in bytes {
        out.push(HEX[(byte >> 4) as usize] as char);
        out.push(HEX[(byte & 0xf) as usize] as char);
    }
    out
}

fn write_note(dir: &Path, text: &str) {
    let folder = dir.join("zh-voice");
    let _ = std::fs::create_dir_all(&folder);
    let _ = std::fs::write(folder.join("install-note.txt"), text);
}

fn copy_executable(source: &Path, destination: &Path) -> std::io::Result<()> {
    let stage = destination.with_extension(format!("tmp-{}", std::process::id()));
    let mut input = std::fs::File::open(source)?;
    let mut output = std::fs::OpenOptions::new().write(true).create_new(true).open(&stage)?;
    let result = std::io::copy(&mut input, &mut output).and_then(|_| output.sync_all());
    drop(output);
    let result = result.and_then(|_| std::fs::rename(&stage, destination));
    if result.is_err() {
        let _ = std::fs::remove_file(&stage);
    }
    result
}

/// Swap in the voice-switch executable only when this pak is the one it was built for.
/// A different pak still keeps the loose voice files; the installer does not abort.
fn apply_remake(dir: &Path) -> i32 {
    let live = dir.join("clannad-remake.exe");
    let patched = dir.join("zh-voice").join("clannad-remake.patched.exe");
    let backup = dir.join("clannad-remake.exe.official");
    if !patched.is_file() {
        write_note(dir, "没有找到语音开关程序，只安装了语音文件。\n");
        return 0;
    }
    if !pak_matches(dir) {
        write_note(
            dir,
            "资源包和这版语音开关不是同一次构建。\n\
             语音文件已经装上，官方程序没有被替换，游戏可以照常从原来的图标启动。\n\
             此时为中文语音。要听日语，请用「CLANNAD 中文语音」启动并选择日语。\n\
             作者若只改了程序、资源包没变，重新运行安装包就会装上游戏内切换。\n",
        );
        return 0;
    }
    if same_file(&live, &patched) {
        write_note(
            dir,
            "游戏程序已经是带语音切换的这一版，没有再覆盖。\n\
             设置 → 音频 → 角色语音。\n",
        );
        return 0;
    }
    if path_present(&backup) && !same_file(&live, &backup) {
        write_note(dir, "当前游戏程序与已有备份不同。保留两个文件，只安装中文语音。\n");
        return 1;
    }
    if !path_present(&backup) {
        if let Err(error) = copy_executable(&live, &backup) {
            write_note(dir, &format!("备份官方程序失败，没有替换：{error}\n"));
            return 1;
        }
    }
    match copy_executable(&patched, &live) {
        Ok(()) => write_note(
            dir,
            "已启用游戏内语音切换。原来的程序在 clannad-remake.exe.official。\n\
             仍从原来的 CLANNAD 图标启动。设置 → 音频 → 角色语音。\n",
        ),
        Err(error) => {
            write_note(dir, &format!("替换程序失败，语音文件和原程序仍可用：{error}\n"));
            return 1;
        }
    }
    0
}

fn restore_remake(dir: &Path) -> i32 {
    let live = dir.join("clannad-remake.exe");
    let backup = dir.join("clannad-remake.exe.official");
    let patched = dir.join("zh-voice").join("clannad-remake.patched.exe");
    if !backup.is_file() {
        return 0;
    }
    if path_present(&live) && !same_file(&live, &backup) && !same_file(&live, &patched) {
        let message = "当前游戏程序无法确认是本 MOD 替换的版本。程序和备份均已保留。";
        write_note(dir, message);
        return 1;
    }
    if !same_file(&live, &backup) {
        if let Err(error) = copy_executable(&backup, &live) {
            write_note(dir, &format!("还原游戏程序失败，已保留原程序备份：{error}\n"));
            return 1;
        }
    }
    if let Err(error) = std::fs::remove_file(&backup) {
        write_note(dir, &format!("游戏程序已还原，旧备份暂时保留：{error}\n"));
    }
    0
}

fn archive_names(bank: &Path) -> Result<Vec<String>, String> {
    let archive_error = |error| format!("无法读取语音库 {}：{error}", bank.display());
    let mut names = Vec::new();
    for entry in std::fs::read_dir(bank).map_err(archive_error)? {
        let entry = entry.map_err(archive_error)?;
        if entry.path().extension().is_some_and(|ext| ext.eq_ignore_ascii_case("ovk")) {
            let meta = entry.metadata().map_err(archive_error)?;
            if !meta.is_file() || meta.len() == 0 {
                return Err(format!("语音档无效：{}", entry.path().display()));
            }
            names.push(entry.file_name().to_string_lossy().to_ascii_lowercase());
        }
    }
    if names.is_empty() {
        return Err(format!("语音库没有 OVK 文件：{}", bank.display()));
    }
    names.sort_unstable();
    Ok(names)
}

fn discard_old_bank(bank: &Path, archives: &[String]) -> std::io::Result<()> {
    for entry in std::fs::read_dir(bank)? {
        let entry = entry?;
        let name = entry.file_name().to_string_lossy().to_ascii_lowercase();
        if entry.file_type()?.is_file() && archives.binary_search(&name).is_ok() {
            std::fs::remove_file(entry.path())?;
        }
    }
    std::fs::remove_dir(bank)
}

fn install_steam_bank(dir: &Path) -> Result<(), String> {
    let japanese = dir.join("koe.ja");
    let original = if path_present(&japanese) { japanese } else { dir.join("koe") };
    if is_junction(&original) {
        return Err("没有独立的日语语音库，未修改当前语音。".into());
    }
    let originals = archive_names(&original)?;
    let chinese = dir.join("koe.zh");
    let pending = dir.join("zh-voice").join("koe.pending");
    let previous = dir.join("zh-voice").join("koe.previous");
    for bank in [&chinese, &pending, &previous] {
        if path_present(bank) && (!bank.is_dir() || is_junction(bank)) {
            return Err(format!("语音目录不是普通目录：{}", bank.display()));
        }
    }
    if previous.is_dir() {
        if !chinese.is_dir() {
            std::fs::rename(&previous, &chinese).map_err(|error| format!("无法恢复上一版语音库：{error}"))?;
        } else if archive_names(&chinese)? == originals {
            discard_old_bank(&previous, &originals).map_err(|error| format!("无法清理上次安装留下的语音备份：{error}"))?;
        } else {
            return Err("发现上次安装留下的语音备份，当前库不完整。已保留两者。".into());
        }
    }
    if !pending.is_dir() {
        if archive_names(&chinese)? != originals {
            return Err("中文语音库不完整，未切换。".into());
        }
        return switch_koe(dir, true, true);
    }
    if archive_names(&pending)? != originals {
        return Err("新生成的语音库不完整，未切换。".into());
    }
    let had_chinese = chinese.is_dir();
    if had_chinese {
        std::fs::rename(&chinese, &previous).map_err(|error| format!("无法暂存上一版语音库：{error}"))?;
    }
    if let Err(error) = std::fs::rename(&pending, &chinese) {
        if had_chinese {
            std::fs::rename(&previous, &chinese).map_err(|rollback| format!("{error}。旧语音库仍保存在 {}：{rollback}", previous.display()))?;
        }
        return Err(format!("无法启用新语音库：{error}"));
    }
    if let Err(error) = switch_koe(dir, true, true) {
        std::fs::rename(&chinese, &pending).map_err(|rollback| format!("{error}。无法移回新语音库：{rollback}"))?;
        if had_chinese {
            std::fs::rename(&previous, &chinese).map_err(|rollback| format!("{error}。旧语音库仍保存在 {}：{rollback}", previous.display()))?;
        }
        return Err(error);
    }
    if had_chinese {
        let _ = discard_old_bank(&previous, &originals);
    }
    Ok(())
}

fn apply_steam(dir: &Path) -> i32 {
    match install_steam_bank(dir) {
        Ok(()) => {
            write_note(dir, "已接上中文语音。日语原声在 koe.ja，没有删除。\n用「CLANNAD 中文语音」或 Steam 启动。\n");
            0
        }
        Err(error) => {
            write_note(dir, &error);
            1
        }
    }
}

fn restore_steam(dir: &Path) -> i32 {
    let koe = dir.join("koe");
    let japanese = dir.join("koe.ja");
    if path_present(&koe) && !is_junction(&koe) {
        return 0;
    }
    if !path_present(&japanese) && !path_present(&koe) {
        return 0;
    }
    if !japanese.is_dir() || is_junction(&japanese) || archive_names(&japanese).is_err() {
        write_note(dir, "日语备份不可用，已保留当前的语音目录。\n");
        return 1;
    }
    let link = dir.join(format!("koe.uninstall-{}", std::process::id()));
    let had_link = path_present(&koe);
    if had_link {
        if path_present(&link) || std::fs::rename(&koe, &link).is_err() {
            write_note(dir, "无法暂存原语音联接，游戏语音保持原状。\n");
            return 1;
        }
    }
    if let Err(error) = std::fs::rename(&japanese, &koe) {
        let recovered = !had_link || std::fs::rename(&link, &koe).is_ok();
        write_note(dir, &format!("恢复日语语音失败：{error}。恢复此前联接：{recovered}\n"));
        return 1;
    }
    if had_link {
        let _ = std::fs::remove_dir(&link);
    }
    0
}

fn dispatch_install() -> Option<i32> {
    let mut args = std::env::args().skip(1);
    let Some(cmd) = args.next() else {
        return None;
    };
    let dir = args.next().map(PathBuf::from).unwrap_or_else(exe_dir);
    let code = match cmd.as_str() {
        "--apply-remake" => apply_remake(&dir),
        "--restore-remake" => restore_remake(&dir),
        "--apply-steam" => apply_steam(&dir),
        "--restore-steam" => restore_steam(&dir),
        _ => return None,
    };
    Some(code)
}

fn main() {
    if let Some(code) = dispatch_install() {
        std::process::exit(code);
    }
    unsafe {
        SetProcessDPIAware();
        let screen = GetDC(ptr::null_mut());
        let dpi = if screen.is_null() { 96 } else { GetDeviceCaps(screen, 88) };
        if !screen.is_null() {
            ReleaseDC(ptr::null_mut(), screen);
        }
        let scale = if dpi > 72 { dpi as f32 / 96.0 } else { 1.0 };

        let instance = GetModuleHandleW(ptr::null());
        let icon_name = wide("IDI_APP");
        let icon = LoadImageW(instance, icon_name.as_ptr(), 1, 0, 0, 0x0000_8000 | 0x0000_0040);

        {
            let mut state = STATE.lock().unwrap();
            state.scale = scale;
            state.icon = icon as isize;
            let (saved, chinese) = load_config();
            state.chinese = chinese;
            let here = exe_dir();
            if has_engine(&here) {
                state.steam = true;
                state.game_dir = here.display().to_string();
            } else {
                state.steam = false;
                state.game_dir = if !saved.is_empty() && has_koe(Path::new(&saved)) {
                    saved
                } else {
                    detect_game_dir().unwrap_or_default()
                };
            }
        }

        let class_name = wide("ClannadZhLauncher");
        let class = WNDCLASSW {
            style: 0x0002 | 0x0001,
            lpfnWndProc: Some(wndproc),
            cbClsExtra: 0,
            cbWndExtra: 0,
            hInstance: instance,
            hIcon: icon as HICON,
            hCursor: LoadCursorW(ptr::null_mut(), 32512 as *const u16),
            hbrBackground: ptr::null_mut(),
            lpszMenuName: ptr::null(),
            lpszClassName: class_name.as_ptr(),
        };
        RegisterClassW(&class);

        let width = (WIN_W * scale).round() as i32;
        let height = (WIN_H * scale).round() as i32;
        let title = wide("CLANNAD 中文语音");
        let hwnd = CreateWindowExW(
            0,
            class_name.as_ptr(),
            title.as_ptr(),
            0x00CA_0000, // 固定大小、无最大化
            120,
            90,
            width,
            height,
            ptr::null_mut(),
            ptr::null_mut(),
            instance,
            ptr::null(),
        );
        if hwnd.is_null() {
            show_message("窗口创建失败。", "错误");
            return;
        }
        ShowWindow(hwnd, 5);
        UpdateWindow(hwnd);

        let mut msg: MSG = std::mem::zeroed();
        while GetMessageW(&mut msg, ptr::null_mut(), 0, 0) > 0 {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
    }
}
