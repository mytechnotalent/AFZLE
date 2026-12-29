;
; FILE: level.asm
;
; DESCRIPTION:
; Solution: the level lies in a file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 1000                          ; largest level in bytes

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "level.txt", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Level:
  db        "#######", 10                                       ; row 0
  db        "#..k..#", 10                                       ; row 1
  db        "#.###.#", 10                                       ; row 2
  db        "#@..e.#", 10                                       ; row 3
  db        "#######", 10                                       ; row 4
Level_End:
Text:
  db        "player %d %d, walls %d", 10, 0                     ; line for the answer
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Loaded:
  resb      MOST                                                ; the level from the file
Player:
  resd      2                                                   ; column and row

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes a level, loads it and searches the player.
;
; @details ebx is the place, r12d the column, r13d the row, r14d counts walls.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Write]                                   ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Level]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, Level_End-Level                                ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fwrite wrt ..plt                                    ; write the level
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Loaded]                                       ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, MOST                                           ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read at most 1000 bytes
  mov       r15d, eax                                           ; keep how many it were
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
.main_Search:
  lea       r10, [Loaded]                                       ; load address of the level
  xor       ebx, ebx                                            ; begin with byte 0
  xor       r12d, r12d                                          ; column 0
  xor       r13d, r13d                                          ; row 0
  xor       r14d, r14d                                          ; no wall is counted yet
.main_Next:
  movzx     eax, byte [r10+rbx]                                 ; load one letter
  cmp       eax, '#'                                            ; is it a wall?
  jne       .main_Player                                        ; no, ask the next question
  inc       r14d                                                ; count it
.main_Player:
  cmp       eax, '@'                                            ; is it the player?
  jne       .main_Move                                          ; no, go on
  mov       [Player], r12d                                      ; keep the column
  mov       [Player+4], r13d                                    ; keep the row
.main_Move:
  inc       r12d                                                ; go to the next column
  cmp       eax, 10                                             ; is the row at its end?
  jne       .main_Count                                         ; no, go on
  xor       r12d, r12d                                          ; back to column 0
  inc       r13d                                                ; go to the next row
.main_Count:
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, r15d                                           ; compare with the size
  jl        .main_Next                                          ; repeat for all
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Player]                                       ; load the column
  mov       edx, [Player+4]                                     ; load the row
  mov       ecx, r14d                                           ; load the walls
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rdi, [Text_No]                                      ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
