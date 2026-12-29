;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes text without any library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

WRITE                         equ 1                             ; number of the system call
SCREEN                        equ 1                             ; number of the screen

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "Straight to the system.", 10                       ; no 0 at the end
Text_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks Linux itself to write.
;
; @details The system wants to know how many bytes there are.
;
; @param   None
; @retval  eax  0
;
main:
.main_Write:
  mov       eax, WRITE                                          ; what the kernel should do
  mov       edi, SCREEN                                         ; place 1: where to
  lea       rsi, [Text]                                         ; place 2: address of the text
  mov       edx, Text_End-Text                                  ; place 3: how many bytes
  syscall                                                       ; ask the kernel
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
