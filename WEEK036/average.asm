;
; FILE: average.asm
;
; DESCRIPTION:
; A function with room of its own.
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
  db        "average %d, rest %d", 10, 0                        ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates and shows the average of three numbers.
;
; @details sum lies at rbp-4 and rest at rbp-8.
;
; @param   edi  the first number
; @param   esi  the second number
; @param   edx  the third number
; @retval  None
;
Show_Average:
.Show_Average_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; room for the numbers
.Show_Average_Add:
  mov       [rbp-4], edi                                        ; sum is the first number
  add       [rbp-4], esi                                        ; add the second number
  add       [rbp-4], edx                                        ; add the third number
.Show_Average_Divide:
  mov       eax, [rbp-4]                                        ; load the sum
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; eax is the average
  mov       [rbp-8], edx                                        ; keep the rest
.Show_Average_Show:
  mov       esi, eax                                            ; load the average
  mov       edx, [rbp-8]                                        ; load the rest
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
.Show_Average_Pop_Registers:
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Shows two averages.
;
; @details Each call gets a fresh frame.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 10                                             ; load the first number
  mov       esi, 20                                             ; load the second number
  mov       edx, 60                                             ; load the third number
  call      Show_Average                                        ; calculate and show
  mov       edi, 1                                              ; load the first number
  mov       esi, 2                                              ; load the second number
  mov       edx, 5                                              ; load the third number
  call      Show_Average                                        ; calculate and show
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
