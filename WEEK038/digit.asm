;
; FILE: digit.asm
;
; DESCRIPTION:
; Asks the C library if a letter is a digit.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

extern isdigit                                                  ; asks if a letter is a digit
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%c gives %d", 10, 0                                ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calls isdigit with a digit and with a letter.
;
; @details 0 means no. Every other number means yes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Digit:
  mov       edi, '7'                                            ; load a digit
  call      isdigit wrt ..plt                                   ; is it a digit?
  mov       edx, eax                                            ; place 3: the answer
  mov       esi, '7'                                            ; place 2: the letter
  lea       rdi, [Text]                                         ; place 1: address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Letter:
  mov       edi, 'x'                                            ; load a letter
  call      isdigit wrt ..plt                                   ; is it a digit?
  mov       edx, eax                                            ; place 3: the answer
  mov       esi, 'x'                                            ; place 2: the letter
  lea       rdi, [Text]                                         ; place 1: address of the line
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
