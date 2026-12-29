;
; FILE: box.asm
;
; DESCRIPTION:
; Solution: a function that will draw a box one day.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "box at %d, %d with %d x %d points", 10, 0          ; line for one box

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Describes a box. Later it will draw one.
;
; @details It only hands its four numbers on, one place to the right.
;
; @param   edi  place from the left
; @param   esi  place from the top
; @param   edx  width
; @param   ecx  height
; @retval  None
;
Draw_Box:
.Draw_Box_Push_Registers:
  sub       rsp, 8                                              ; keep rsp at 16 bytes
.Draw_Box_Show:
  mov       r8d, ecx                                            ; the height becomes place 5
  mov       ecx, edx                                            ; the width becomes place 4
  mov       edx, esi                                            ; the top becomes place 3
  mov       esi, edi                                            ; the left becomes place 2
  lea       rdi, [Text]                                         ; the line becomes place 1
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.Draw_Box_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws a player and a wall.
;
; @details Both use the same function.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 100                                            ; the player, from the left
  mov       esi, 50                                             ; from the top
  mov       edx, 16                                             ; width
  mov       ecx, 24                                             ; height
  call      Draw_Box                                            ; draw the player
  mov       edi, 0                                              ; the wall, from the left
  mov       esi, 74                                             ; from the top
  mov       edx, 320                                            ; width
  mov       ecx, 8                                              ; height
  call      Draw_Box                                            ; draw the wall
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
