#!/usr/bin/env bash
# Looks up the current release of each tool the workflows install and writes it
# into every workflow's env block. Run it, review `git diff`, commit.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
meta() { curl -fsS "https://repo1.maven.org/maven2/$1/maven-metadata.xml" | grep -oP '(?<=<release>)[^<]+'; }

J=$(meta org/jacoco/jacoco-maven-plugin)
S=$(meta org/sonarsource/scanner/maven/sonar-maven-plugin)
P=$(curl -fsS https://pypi.org/pypi/semgrep/json | python3 -c "import sys,json; print(json.load(sys.stdin)['info']['version'])")
N=$(npm view snyk version)

echo "JaCoCo $J | Sonar Maven $S | Semgrep $P | Snyk $N"
for f in .github/workflows/*.yml; do
  sed -i "s|^  JACOCO_VERSION: .*|  JACOCO_VERSION: \"$J\"|; s|^  SONAR_MAVEN_VERSION: .*|  SONAR_MAVEN_VERSION: \"$S\"|; s|^  SEMGREP_VERSION: .*|  SEMGREP_VERSION: \"$P\"|; s|^  SNYK_VERSION: .*|  SNYK_VERSION: \"$N\"|" "$f"
done
