;
; FILE: checker.asm
;
; DESCRIPTION:
; Solution: draws a small chessboard.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 8                             ; places in each direction

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws eight rows with eight places.
;
; @details A place is dark if row plus column is odd.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, 0                                              ; begin with the first row
.main_Row:
  mov       r12d, 0                                             ; begin with the first column
.main_Column:
  lea       eax, [rbx+r12]                                      ; row plus column
  mov       edi, '#'                                            ; expect a dark place
  test      eax, 1                                              ; is the sum odd?
  jnz       .main_Draw                                          ; yes, draw it
  mov       edi, '.'                                            ; it is a bright place
.main_Draw:
  call      putchar wrt ..plt                                   ; draw one place
  inc       r12d                                                ; go to the next column
  cmp       r12d, SIZE                                          ; compare with the size
  jl        .main_Column                                        ; repeat for the whole row
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, SIZE                                           ; compare with the size
  jl        .main_Row                                           ; repeat for all rows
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
