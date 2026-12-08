use std::{env, fs, path::PathBuf};

fn main() {
    println!("cargo:rerun-if-changed=app-icon.ico");
    if env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }
    let out = PathBuf::from(env::var_os("OUT_DIR").expect("OUT_DIR"));
    fs::copy("app-icon.ico", out.join("app-icon.ico")).expect("copy icon into OUT_DIR");

    let resource = r#"IDI_APP ICON "app-icon.ico"
1 VERSIONINFO
FILEVERSION 1,0,0,0
PRODUCTVERSION 1,0,0,0
FILEOS 0x40004
FILETYPE 0x1
{
  BLOCK "StringFileInfo"
  {
    BLOCK "040904B0"
    {
      VALUE "FileDescription", "CLANNAD Chinese Voice Launcher"
      VALUE "ProductName", "CLANNAD Chinese Voice"
      VALUE "FileVersion", "1.0.0"
    }
  }
  BLOCK "VarFileInfo"
  {
    VALUE "Translation", 0x409, 1200
  }
}
"#;
    let rc = out.join("launcher.rc");
    fs::write(&rc, resource).expect("write resource script");
    embed_resource::compile_for(
        rc,
        ["clannad-launcher"],
        embed_resource::ParamsIncludeDirs([out]),
    )
    .manifest_required()
    .expect("embed Windows icon");
}
