import static Maze.*

int walk(int count) {
    int moved = 0
    for (int i = 0; i < count; i++) {
        move()
        moved += 1
    }
    return moved
}

void turnAround() {
    turnLeft()
    String facing = "back\tagain"
}

def total = walk(2)
turnAround()
2.times {
    total += 1
}
def seen = [1, 2]
