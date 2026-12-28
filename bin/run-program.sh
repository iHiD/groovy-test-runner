#!/usr/bin/env bash

# Synopsis:
# Run the program in a folder once. bin/build-program.sh must have compiled it first.

# Arguments:
# $1: path to the folder that holds the program

# Environment:
# INTEROP_CALLS and INTEROP_REPLIES are the paths of two named pipes, set by the caller.
# The program inherits them, and its library uses them to talk to the caller.

# Output:
# The program's output, error output and exit code.

# Example:
# INTEROP_CALLS=/tmp/calls INTEROP_REPLIES=/tmp/replies ./bin/run-program.sh path/to/program/folder/

if [ -z "$1" ]; then
    echo "usage: ./bin/run-program.sh path/to/program/folder/" >&2
    exit 1
fi

# The program inherits this open end of the calls pipe, so a caller that reads
# the pipe until it closes also reads the program's calls.
if [ -n "${INTEROP_CALLS:-}" ]; then
    exec 9> "${INTEROP_CALLS}"
    printf '@launched\tprograms.stdout\tprograms.executed_lines\tprograms.stdout_per_line\n' >&9
fi

cd "$1" || exit 1

if [ ! -f classes/Main.class ]; then
    echo "This folder has no compiled program. Run bin/build-program.sh on it first." >&2
    exit 1
fi

# The image holds the Groovy jar in Maven's cache, at the version named in pom.xml.
groovy_version=$(sed -n 's:.*<groovy.version>\(.*\)</groovy.version>.*:\1:p' /root/pom.xml)
groovy_jar="/root/.m2/repository/org/apache/groovy/groovy/${groovy_version}/groovy-${groovy_version}.jar"

exec java -javaagent:/opt/test-runner/stdout-per-line.jar=Main.groovy -cp "classes:/opt/test-runner/line-trace.jar:${groovy_jar}" Main
