;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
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
Pair:
  dd        9, 4                                                ; two numbers
Text:
  db        "%d %d", 10, 0                                      ; line for both

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts two numbers in the right order.
;
; @details rbx is the address of the pair.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Pair]                                         ; load address of the pair
  mov       eax, [rbx]                                          ; load the first number
  mov       ecx, [rbx+4]                                        ; load the second number
  cmp       eax, ecx                                            ; compare both
  jle       .main_Show                                          ; they are in order already
  mov       [rbx], ecx                                          ; the smaller one goes first
  mov       [rbx+4], eax                                        ; the larger one goes second
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [rbx]                                          ; load the first number
  mov       edx, [rbx+4]                                        ; load the second number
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
