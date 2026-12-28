#!/usr/bin/env bash
# Resolve and execute the released plugin with an independent project and empty cache.
set -euo pipefail
version=${1:?Usage: verify-packages-consumer.sh RELEASE_VERSION [REPOSITORY_URL]}
repository_url=${2:-https://packages.fluxzero.io/maven}
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 2
root=$(cd "$(dirname "$0")/../.." && pwd)
consumer=$(mktemp -d)
trap 'rm -rf "$consumer"' EXIT
cat > "$consumer/settings.xml" <<'XML'
<settings xmlns="http://maven.apache.org/SETTINGS/1.2.0"/>
XML
cat > "$consumer/pom.xml" <<XML
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>example.consumer</groupId><artifactId>link-check</artifactId><version>1.0.0</version>
  <pluginRepositories><pluginRepository>
    <id>fluxzero-plugins</id><url>$repository_url</url>
    <snapshots><enabled>false</enabled></snapshots>
  </pluginRepository></pluginRepositories>
  <build><plugins><plugin>
    <groupId>io.fluxzero</groupId><artifactId>lychee-maven-plugin</artifactId><version>$version</version>
    <configuration><args><arg>--offline</arg></args></configuration>
  </plugin></plugins></build>
</project>
XML
printf '# Target\n' > "$consumer/target.md"
printf '[Valid link](target.md)\n' > "$consumer/README.md"
# Restrict resolution at the source. Central can supply dependencies, but never the plugin.
mkdir "$consumer/filters"
printf '%s\n' '*' '!io.fluxzero' > "$consumer/filters/groupId-central.txt"
printf '%s\n' 'io.fluxzero' > "$consumer/filters/groupId-fluxzero-plugins.txt"
args=(-B -ntp -itr -s "$consumer/settings.xml" -gs "$consumer/settings.xml"
      -Dmaven.repo.local="$consumer/repository"
      -Daether.remoteRepositoryFilter.groupId=true
      -Daether.remoteRepositoryFilter.groupId.basedir="$consumer/filters"
      -f "$consumer/pom.xml" "io.fluxzero:lychee-maven-plugin:$version:check")
"$root/mvnw" "${args[@]}"
artifact="$consumer/repository/io/fluxzero/lychee-maven-plugin/$version"
# Maven may proceed with a missing POM.
if [[ ! -s "$artifact/lychee-maven-plugin-$version.pom" ]]; then
  echo "Missing POM for lychee-maven-plugin $version from $repository_url" >&2
  exit 1
fi
unzip -p "$artifact/lychee-maven-plugin-$version.jar" META-INF/maven/plugin.xml | grep '<goal>check</goal>'
printf '[Broken link](does-not-exist.md)\n' > "$consumer/README.md"
if "$root/mvnw" "${args[@]}" > "$consumer/broken.log" 2>&1; then
  cat "$consumer/broken.log"
  echo 'Broken link unexpectedly passed' >&2
  exit 1
fi
if ! grep -F 'does-not-exist.md' "$consumer/broken.log" || ! grep -F 'lychee reported broken links' "$consumer/broken.log"; then
  cat "$consumer/broken.log" >&2
  exit 1
fi
echo "Verified $version from Fluxzero Packages: valid link passes, broken link fails."
