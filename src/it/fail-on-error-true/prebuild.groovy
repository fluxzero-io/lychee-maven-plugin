File binary = new File(basedir, "target/lychee-bin/lychee-v1.2.4/lychee")
binary.parentFile.mkdirs()
binary.bytes = new File(basedir, "fake-lychee.sh").bytes
assert binary.setExecutable(true)
return true
