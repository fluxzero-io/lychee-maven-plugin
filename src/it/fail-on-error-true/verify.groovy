String out = new File(basedir, "build.log").getText("UTF-8")
assert out.contains("lychee reported broken links. Exit code: 2")
return true
