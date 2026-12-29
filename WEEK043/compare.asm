;
; FILE: compare.asm
;
; DESCRIPTION:
; Step 1 of the project: one single guess.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

SECRET                        equ 70                            ; the number to find

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "Your guess: ", 0                                   ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Right:
  db        "Right!", 10, 0                                     ; line for the secret number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares one guess with the secret number.
;
; @details There are three answers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Ask:
  lea       rdi, [Text_Ask]                                     ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Format]                                       ; load address of the format
  lea       rsi, [Guess]                                        ; load address of the guess
  xor       eax, eax                                            ; no numbers with a point follow
  call      scanf wrt ..plt                                     ; wait for the guess
.main_Compare:
  lea       rdi, [Text_Low]                                     ; expect that it is too low
  cmp       dword [Guess], SECRET                               ; compare both numbers
  jl        .main_Show                                          ; branch if it is less
  lea       rdi, [Text_High]                                    ; expect that it is too high
  jg        .main_Show                                          ; branch if it is greater
  lea       rdi, [Text_Right]                                   ; it must be right
.main_Show:
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
