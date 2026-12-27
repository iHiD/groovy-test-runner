import groovy.transform.CompileStatic

@CompileStatic
final class Interop {
    private static final Writer CALLS = new FileWriter(System.getenv('INTEROP_CALLS'))
    private static final BufferedReader REPLIES = new BufferedReader(new FileReader(System.getenv('INTEROP_REPLIES')))

    static {
        send('program_started', 0)
    }

    static String exec(String name, Object... args) {
        send(name, callerLine(), args)
    }

    // Groovy puts its own frames between a caller and the method it calls,
    // so the student's frame is found by its file and not by its position.
    private static int callerLine() {
        for (StackTraceElement frame : new Throwable().stackTrace) {
            if (frame.fileName == 'Main.groovy' && frame.lineNumber > 0) {
                return frame.lineNumber
            }
        }
        0
    }

    private static synchronized String send(String name, int line, Object... args) {
        StringBuilder call = new StringBuilder(name).append('\t').append(line)
        for (Object arg : args) {
            call.append('\t').append(arg)
        }
        CALLS.write(call.append('\n').toString())
        CALLS.flush()

        String[] reply = (REPLIES.readLine() ?: '').split('\t', 2)
        if (reply[0] == 'done') {
            stop(0)
        }
        if (reply[0] != 'ok') {
            stop(1)
        }
        reply.length > 1 ? reply[1] : ''
    }

    private static void stop(int code) {
        System.out.flush()
        System.err.flush()
        Runtime.runtime.halt(code)
    }
}
