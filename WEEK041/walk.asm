;
; FILE: walk.asm
;
; DESCRIPTION:
; Solution: walks through a room with four keys.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 10                            ; places in one row
HEIGHT                        equ 4                             ; number of rows

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws the room with the player in it.
;
; @details @ is the player, . is the floor.
;
; @param   edi  column of the player
; @param   esi  row of the player
; @retval  None
;
Draw_Room:
.Draw_Room_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       r13d, edi                                           ; keep the column
  mov       r14d, esi                                           ; keep the row
  mov       ebx, 0                                              ; begin with the first row
.Draw_Room_Row:
  mov       r12d, 0                                             ; begin with the first column
.Draw_Room_Column:
  mov       edi, '.'                                            ; expect the floor
  cmp       ebx, r14d                                           ; is it the row of the player?
  jne       .Draw_Room_Draw                                     ; no, floor
  cmp       r12d, r13d                                          ; is it the column of the player?
  jne       .Draw_Room_Draw                                     ; no, floor
  mov       edi, '@'                                            ; it is the player
.Draw_Room_Draw:
  call      putchar wrt ..plt                                   ; draw one place
  inc       r12d                                                ; go to the next column
  cmp       r12d, WIDTH                                         ; compare with the width
  jl        .Draw_Room_Column                                   ; repeat for the whole row
  mov       edi, 10                                             ; load the code for a new line
  call      putchar wrt ..plt                                   ; end the row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, HEIGHT                                         ; compare with the height
  jl        .Draw_Room_Row                                      ; repeat for all rows
.Draw_Room_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   edi  the number
; @param   esi  the lower limit
; @param   edx  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, edi                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, esi                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, esi                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, edx                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, edx                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Moves the player with w, a, s and d until q.
;
; @details rbx is the column and r12 is the row.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, 4                                              ; begin in the middle
  mov       r12d, 1                                             ; second row
.main_Draw:
  mov       edi, ebx                                            ; load the column
  mov       esi, r12d                                           ; load the row
  call      Draw_Room                                           ; draw everything
.main_Read:
  call      getchar wrt ..plt                                   ; read one letter
  cmp       eax, 'q'                                            ; quit?
  je        .main_Done                                          ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  je        .main_Done                                          ; branch if there is none
  cmp       eax, 'a'                                            ; left?
  je        .main_Left                                          ; branch if it is
  cmp       eax, 'd'                                            ; right?
  je        .main_Right                                         ; branch if it is
  cmp       eax, 'w'                                            ; up?
  je        .main_Up                                            ; branch if it is
  cmp       eax, 's'                                            ; down?
  je        .main_Down                                          ; branch if it is
  jmp       .main_Read                                          ; ignore everything else
.main_Left:
  dec       ebx                                                 ; one place to the left
  jmp       .main_Stay_Inside                                   ; go on
.main_Right:
  inc       ebx                                                 ; one place to the right
  jmp       .main_Stay_Inside                                   ; go on
.main_Up:
  dec       r12d                                                ; one row up
  jmp       .main_Stay_Inside                                   ; go on
.main_Down:
  inc       r12d                                                ; one row down
.main_Stay_Inside:
  mov       edi, ebx                                            ; load the column
  mov       esi, 0                                              ; load the first column
  mov       edx, WIDTH-1                                        ; load the last column
  call      Clamp                                               ; keep it inside
  mov       ebx, eax                                            ; keep the new column
  mov       edi, r12d                                           ; load the row
  mov       esi, 0                                              ; load the first row
  mov       edx, HEIGHT-1                                       ; load the last row
  call      Clamp                                               ; keep it inside
  mov       r12d, eax                                           ; keep the new row
  jmp       .main_Draw                                          ; draw the new picture
.main_Done:
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
