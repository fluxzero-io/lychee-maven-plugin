String out = new File(basedir, "build.log").getText("UTF-8")
assert out.contains("linuxVariant must be either 'gnu' or 'musl'")
return true
