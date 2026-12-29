;
; FILE: adding.asm
;
; DESCRIPTION:
; Solution: adds numbers until you type 0.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Format:
  db        "%d", 0                                             ; what scanf should look for
Text:
  db        "The sum is %d", 10, 0                              ; line for the result

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Number:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads numbers in a loop and adds them.
;
; @details It also ends if the input is no number.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, 0                                              ; nothing is added yet
.main_Next:
  lea       rdi, [Format]                                       ; load address of the format
  lea       rsi, [Number]                                       ; load address of the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      scanf wrt ..plt                                     ; wait for a number
  cmp       eax, 1                                              ; was one number understood?
  jne       .main_Show                                          ; no, that is the end
  cmp       dword [Number], 0                                   ; was it 0?
  je        .main_Show                                          ; yes, that is the end
  add       ebx, [Number]                                       ; add it
  jmp       .main_Next                                          ; read the next one
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the sum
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
