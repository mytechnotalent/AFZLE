;
; FILE: codes.asm
;
; DESCRIPTION:
; Shows the number of every letter of a text.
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
Phrase:
  db        "Hi, Ada!", 0                                       ; text to look at
Text:
  db        "%c  %3d  %02X", 10, 0                              ; line for one letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through a text byte by byte.
;
; @details rbx is the address of the letter.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Phrase]                                       ; load address of the text
.main_Next:
  movzx     esi, byte [rbx]                                     ; load one letter
  cmp       esi, 0                                              ; is this the end?
  je        .main_Pop_Registers                                 ; yes, stop
  mov       edx, esi                                            ; the same as a decimal number
  mov       ecx, esi                                            ; and as a hex number
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       rbx                                                 ; go to the next letter
  jmp       .main_Next                                          ; repeat
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
