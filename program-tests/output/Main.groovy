import static Maze.*

def step() {
    move()
    println 'moved'
}

println 'Starting'
step()
print 'a\t'; println 'b\\c'
2.times { print 'r' }
printf('%d moves', 3)
