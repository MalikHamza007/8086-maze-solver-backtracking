.model small
jumps
.stack 100h
.data

mazeW EQU 17
mazeH EQU 9
mazeSize EQU mazeW * mazeH
maxStack EQU 200

titleMsg db 13,10,"========================================",13,10
         db " Maze Solver using Backtracking Algorithm",13,10
         db " 8086 Assembly Language - DOSBox",13,10
         db "========================================",13,10,"$"

beforeMsg db 13,10,"Original Maze:",13,10,"$"
afterMsg  db 13,10,"Solved Maze:",13,10,"$"
successMsg db 13,10,"Path Found Successfully!",13,10,"$"
failMsg db 13,10,"No Path Found!",13,10,"$"
pressMsg db 13,10,"Press any key to start solving...",13,10,"$"

newline db 13,10,"$"

; Maze symbols:
; # = wall
; S = start
; E = end
; space = open path
; . = solved path
; x = dead end temporary marker

maze db "#################"
     db "#S     #        #"
     db "#####  #  ##### #"
     db "#      #      # #"
     db "# ####### ##  # #"
     db "#       # ##    #"
     db "# ### # # #######"
     db "#     #        E#"
     db "#################"

stackR db maxStack dup(0)
stackC db maxStack dup(0)
stackD db maxStack dup(0)

stackTop dw 0FFFFh

currentR db 0
currentC db 0
newR db 0
newC db 0

rowTemp db 0
colTemp db 0
direction db 0
found db 0

.code

main proc
    mov ax, @data
    mov ds, ax

    call ClearScreen

    lea dx, titleMsg
    call PrintString

    lea dx, beforeMsg
    call PrintString

    call DisplayMaze

    lea dx, pressMsg
    call PrintString
    call WaitKey

    call SolveMaze
    call CleanDeadEnds

    call ClearScreen

    lea dx, titleMsg
    call PrintString

    lea dx, afterMsg
    call PrintString

    call DisplayMaze

    cmp found, 1
    je ShowSuccess

ShowFail:
    lea dx, failMsg
    call PrintString
    jmp EndProgram

ShowSuccess:
    lea dx, successMsg
    call PrintString

EndProgram:
    mov ah, 4Ch
    int 21h
main endp

; =========================
; Print string using DOS int 21h
; Input: DX = address of string ending with $
; =========================
PrintString proc
    mov ah, 09h
    int 21h
    ret
PrintString endp

; =========================
; Wait for key press
; =========================
WaitKey proc
    mov ah, 08h
    int 21h
    ret
WaitKey endp

; =========================
; Clear screen
; =========================
ClearScreen proc
    mov ah, 00h
    mov al, 03h
    int 10h
    ret
ClearScreen endp

; =========================
; Display maze row by row
; =========================
DisplayMaze proc
    mov si, offset maze
    mov bx, mazeH

DisplayRow:
    mov cx, mazeW

DisplayCol:
    mov dl, [si]
    mov ah, 02h
    int 21h

    inc si
    loop DisplayCol

    lea dx, newline
    call PrintString

    dec bx
    jnz DisplayRow

    ret
DisplayMaze endp

; =========================
; Calculate index in maze
; Formula: index = row * mazeW + col
; Input: AL = row, BL = col
; Output: SI = index
; =========================
CalcIndex proc
    xor ah, ah
    mov cl, mazeW
    mul cl              ; AX = row * mazeW

    mov si, ax

    xor ax, ax
    mov al, bl
    add si, ax          ; SI = row * mazeW + col

    ret
CalcIndex endp

; =========================
; Find starting point S
; Stores row and col in currentR/currentC
; =========================
FindStart proc
    mov rowTemp, 0

FindRowLoop:
    cmp rowTemp, mazeH
    jae FindStartEnd

    mov colTemp, 0

FindColLoop:
    cmp colTemp, mazeW
    jae NextFindRow

    mov al, rowTemp
    mov bl, colTemp
    call CalcIndex

    cmp maze[si], 'S'
    je StartFound

    inc colTemp
    jmp FindColLoop

NextFindRow:
    inc rowTemp
    jmp FindRowLoop

StartFound:
    mov al, rowTemp
    mov currentR, al

    mov al, colTemp
    mov currentC, al

FindStartEnd:
    ret
FindStart endp

; =========================
; Solve maze using Backtracking
; Direction order:
; 0 = Right
; 1 = Down
; 2 = Left
; 3 = Up
; =========================
SolveMaze proc
    call FindStart

    ; Push start position into stack
    mov stackTop, 0
    mov bx, 0

    mov al, currentR
    mov stackR[bx], al

    mov al, currentC
    mov stackC[bx], al

    mov stackD[bx], 0

MainSolveLoop:
    cmp stackTop, 0FFFFh
    je NoSolution

    mov bx, stackTop

    mov al, stackD[bx]
    cmp al, 4
    jb TryDirection

    ; If all directions tried, backtrack
    mov al, stackR[bx]
    mov currentR, al

    mov al, stackC[bx]
    mov currentC, al

    ; Mark current cell as dead end if it is not S
    mov al, currentR
    mov bl, currentC
    call CalcIndex

    cmp maze[si], 'S'
    je SkipDeadMark

    mov maze[si], 'x'

SkipDeadMark:
    dec stackTop
    jmp MainSolveLoop

TryDirection:
    mov direction, al
    inc stackD[bx]

    mov al, stackR[bx]
    mov currentR, al

    mov al, stackC[bx]
    mov currentC, al

    ; Copy current position to new position
    mov al, currentR
    mov newR, al

    mov al, currentC
    mov newC, al

    cmp direction, 0
    je MoveRight

    cmp direction, 1
    je MoveDown

    cmp direction, 2
    je MoveLeft

    cmp direction, 3
    je MoveUp

MoveRight:
    inc newC
    jmp CheckNewCell

MoveDown:
    inc newR
    jmp CheckNewCell

MoveLeft:
    dec newC
    jmp CheckNewCell

MoveUp:
    dec newR
    jmp CheckNewCell

CheckNewCell:
    mov al, newR
    mov bl, newC
    call CalcIndex

    mov al, maze[si]

    cmp al, 'E'
    je PathFound

    cmp al, ' '
    je MoveToNewCell

    ; If wall, visited, or dead end, try next direction
    jmp MainSolveLoop

MoveToNewCell:
    mov maze[si], '.'

    inc stackTop
    mov bx, stackTop

    mov al, newR
    mov stackR[bx], al

    mov al, newC
    mov stackC[bx], al

    mov stackD[bx], 0

    jmp MainSolveLoop

PathFound:
    mov found, 1
    ret

NoSolution:
    mov found, 0
    ret

SolveMaze endp

; =========================
; Remove temporary dead-end x marks
; =========================
CleanDeadEnds proc
    mov si, offset maze
    mov cx, mazeSize

CleanLoop:
    cmp byte ptr [si], 'x'
    jne SkipClean

    mov byte ptr [si], ' '

SkipClean:
    inc si
    loop CleanLoop

    ret
CleanDeadEnds endp

end main