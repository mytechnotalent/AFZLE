;
; FILE: double.asm
;
; DESCRIPTION:
; Reads a number and doubles it.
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
Text_Ask:
  db        "A number, please: ", 0                             ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Answer:
  db        "Twice as much is %d", 10, 0                        ; answer
Text_Wrong:
  db        "That is not a number.", 10, 0                      ; line for nonsense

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
; @brief   Asks for a number and shows its double.
;
; @details scanf gives back how many numbers it understood.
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
  lea       rsi, [Number]                                       ; load address of the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      scanf wrt ..plt                                     ; wait for the number
.main_Check:
  cmp       eax, 1                                              ; was one number understood?
  jne       .main_Wrong                                         ; no, complain
.main_Answer:
  mov       esi, [Number]                                       ; load the number
  add       esi, esi                                            ; double it
  lea       rdi, [Text_Answer]                                  ; load address of the answer
  jmp       .main_Show                                          ; skip the other part
.main_Wrong:
  lea       rdi, [Text_Wrong]                                   ; load address of the bad line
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
