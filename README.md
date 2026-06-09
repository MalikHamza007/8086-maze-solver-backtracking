# 8086 Maze Solver Using Backtracking

An interactive maze solver written in 8086 assembly language. The program uses
depth-first search with backtracking to find a path from `S` (start) to `E`
(end).

## Maze Symbols

- `#` - wall
- `S` - starting position
- `E` - destination
- ` ` - open cell
- `.` - solution path

## Algorithm

The solver maintains explicit row, column, and direction stacks. From each
position, it tries moving right, down, left, and up. A position is removed from
the stack when all four directions have been exhausted, allowing the search to
backtrack until it reaches the destination or determines that no path exists.

## Build and Run

Use Turbo Assembler and Turbo Link inside DOSBox:

```dos
tasm MAZE.ASM
tlink MAZE.OBJ
MAZE.EXE
```

The program first displays the original maze. Press any key to run the solver
and display the resulting path.

## Project Files

- `MAZE.ASM` - complete source code
- `LICENSE` - MIT license
