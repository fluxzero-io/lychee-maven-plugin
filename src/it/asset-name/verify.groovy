String out = new File(basedir, "build.log").getText("UTF-8")
assert out.contains("http://127.0.0.1:9/lychee-v1.0.0/custom-asset.tar.gz")
return true
