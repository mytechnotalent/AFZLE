;
; FILE: pages.asm
;
; DESCRIPTION:
; Solution: how many pages does a picture need?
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
  db        "%d bytes, %d pages, %d bytes stay empty", 10, 0    ; line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates for a picture with 320 times 200 points.
;
; @details Every point has 4 bytes. A part of a page is not possible.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, 320*200*4                                      ; load the bytes
  lea       eax, [rsi+4095]                                     ; expect a part of a page
  shr       eax, 12                                             ; divide by 4096
  mov       edx, eax                                            ; load the pages
  shl       eax, 12                                             ; multiply by 4096
  sub       eax, esi                                            ; subtract the bytes that are used
  mov       ecx, eax                                            ; load the rest
  lea       rdi, [Text]                                         ; load address of the line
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
