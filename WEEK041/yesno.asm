;
; FILE: yesno.asm
;
; DESCRIPTION:
; Solution: asks until the answer is y or n.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "Play again? (y/n)", 0                              ; question
Text_Yes:
  db        "Here we go!", 0                                    ; line for yes
Text_No:
  db        "Goodbye!", 0                                       ; line for no

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Waits for one of two letters.
;
; @details Every other letter is ignored, also the Enter key.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Text_Ask]                                     ; load address of the question
  call      puts wrt ..plt                                      ; show it
.main_Next:
  call      getchar wrt ..plt                                   ; read one letter
  cmp       eax, 'y'                                            ; is it yes?
  je        .main_Yes                                           ; branch if it is
  cmp       eax, 'n'                                            ; is it no?
  je        .main_No                                            ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  jne       .main_Next                                          ; there is, ask for the next letter
.main_No:
  lea       rdi, [Text_No]                                      ; load address of the last line
  jmp       .main_Show                                          ; skip the other part
.main_Yes:
  lea       rdi, [Text_Yes]                                     ; load address of the good line
.main_Show:
  call      puts wrt ..plt                                      ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
