import groovy.transform.CompileStatic

@CompileStatic
final class Maze {

    // Moves the character one cell forward.
    static void move() {
        Interop.exec('move')
    }

    // Turns the character 90 degrees to its left.
    static void turnLeft() {
        Interop.exec('turn_left')
    }

    // Turns the character 90 degrees to its right.
    static void turnRight() {
        Interop.exec('turn_right')
    }

    // Says whether the cell ahead of the character is free.
    static boolean canMove() {
        Interop.exec('can_move') == 'true'
    }

    // Says whether the cell to the character's left is free.
    static boolean canTurnLeft() {
        Interop.exec('can_turn_left') == 'true'
    }

    // Says whether the cell to the character's right is free.
    static boolean canTurnRight() {
        Interop.exec('can_turn_right') == 'true'
    }
}
