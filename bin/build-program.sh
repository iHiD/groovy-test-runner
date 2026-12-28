#!/usr/bin/env bash

# Synopsis:
# Compile the program in a folder, so that bin/run-program.sh can run it.

# Arguments:
# $1: path to the folder that holds the program, with Main.groovy as its entry file

# Output:
# Writes the compiled classes to the classes folder inside the program's folder.
# The output, error output and exit code are the compiler's.

# Example:
# ./bin/build-program.sh path/to/program/folder/

if [ -z "$1" ]; then
    echo "usage: ./bin/build-program.sh path/to/program/folder/" >&2
    exit 1
fi

if [ -n "${INTEROP_CALLS:-}" ]; then
    printf '@launched\tprograms.stdout\tprograms.executed_lines\tprograms.stdout_per_line\tprograms.structured_errors\n' > "${INTEROP_CALLS}"
fi

runner_dir=$(cd "$(dirname "$0")/.." && pwd)

cd "$1" || exit 1

# The image holds the Groovy jar in Maven's cache, at the version named in pom.xml.
groovy_version=$(sed -n 's:.*<groovy.version>\(.*\)</groovy.version>.*:\1:p' /root/pom.xml)
groovy_jar="/root/.m2/repository/org/apache/groovy/groovy/${groovy_version}/groovy-${groovy_version}.jar"

# The compiler takes every Groovy file in the folder, so Main.groovy can use the others.
compiler_output=$(mktemp)
java -cp "${groovy_jar}" \
    org.codehaus.groovy.tools.FileSystemCompiler -d classes *.groovy 2> "${compiler_output}"
exit_code=$?
cat "${compiler_output}" >&2

if [ "${exit_code}" -ne 0 ] && [ -n "${INTEROP_CALLS:-}" ]; then
    awk -v mode=compile -f "${runner_dir}/bin/program_errors.awk" "${compiler_output}" > "${INTEROP_CALLS}"
fi
rm "${compiler_output}"
[ "${exit_code}" -eq 0 ] || exit "${exit_code}"

# The classes from Main.groovy are rewritten to report each line they run (see docs/programs/executed_lines.md).
exec java -XX:TieredStopAtLevel=1 -cp /opt/test-runner/line-trace.jar linetrace.Rewriter Main.groovy classes "${groovy_jar}"
