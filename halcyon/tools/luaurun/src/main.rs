use mlua::prelude::*;
use std::{env, fs, path::PathBuf};
fn main() -> LuaResult<()> {
    let args: Vec<String> = env::args().collect();
    let path = PathBuf::from(&args[1]);
    let lua = Lua::new();
    let root = path.parent().unwrap().to_path_buf();
    // readfile(path) helper so a pure-Luau require shim can load modules
    let rf = lua.create_function(|_, p: String| Ok(fs::read_to_string(&p).ok()))?;
    lua.globals().set("__readfile", rf)?;
    let ld = lua.create_function(|lua, (src, name): (String, String)| {
        lua.load(&src).set_name(name).into_function()
    })?;
    lua.globals().set("__load", ld)?;
    lua.globals().set("__root", root.to_string_lossy().to_string())?;
    let src = fs::read_to_string(&path).expect("read");
    match lua.load(&src).set_name(path.to_string_lossy()).exec() {
        Ok(_) => Ok(()),
        Err(e) => { eprintln!("{e}"); std::process::exit(1) }
    }
}
