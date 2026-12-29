;
; FILE: scores.asm
;
; DESCRIPTION:
; Solution: a table of scores in straight columns.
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
  db        "%-8s %6d", 10, 0                                   ; name left, points right
Name_1:
  db        "Ada", 0                                            ; first player
Name_2:
  db        "Grace", 0                                          ; second player
Name_3:
  db        "Alan", 0                                           ; third player

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows three players with their points.
;
; @details The widths in the text make the columns.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_1]                                       ; load address of the name
  mov       edx, 12500                                          ; load the points
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_2]                                       ; load address of the name
  mov       edx, 980                                            ; load the points
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_3]                                       ; load address of the name
  mov       edx, 42                                             ; load the points
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
