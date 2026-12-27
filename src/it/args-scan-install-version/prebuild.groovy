File binary = new File(basedir, "target/bin-cache/lychee-v9.9.9/lychee")
binary.parentFile.mkdirs()
binary.bytes = new File(basedir, "fake-lychee.sh").bytes
assert binary.setExecutable(true)
return true
