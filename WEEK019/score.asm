;
; FILE: score.asm
;
; DESCRIPTION:
; Counts the points of a player.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

START                         equ 100                           ; points at the start
ENEMY                         equ 250                           ; points for an enemy
DAMAGE                        equ 30                            ; points that are lost

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "score %d", 10, 0                                   ; line for the points

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds and subtracts points.
;
; @details ebx holds the points all the time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, START                                          ; begin with the first points
.main_Add:
  add       ebx, ENEMY                                          ; an enemy is defeated
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the points
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Subtract:
  sub       ebx, DAMAGE                                         ; the player is hit
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the points
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_One:
  inc       ebx                                                 ; one more point
  inc       ebx                                                 ; and another one
  dec       ebx                                                 ; one point less
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the points
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
