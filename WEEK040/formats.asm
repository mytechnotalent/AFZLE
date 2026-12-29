;
; FILE: formats.asm
;
; DESCRIPTION:
; Shows one number in many ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 65                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Decimal:
  db        "%%d    [%d]", 10, 0                                ; decimal
Text_Wide:
  db        "%%6d   [%6d]", 10, 0                               ; six places
Text_Left:
  db        "%%-6d  [%-6d]", 10, 0                              ; six places, at the left
Text_Zeros:
  db        "%%06d  [%06d]", 10, 0                              ; six places with zeros
Text_Hex:
  db        "%%X    [%X]", 10, 0                                ; hex
Text_Letter:
  db        "%%c    [%c]", 10, 0                                ; letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands the same number to printf six times.
;
; @details Only the text decides what appears.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Text_Decimal]                                 ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Wide]                                    ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Left]                                    ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Zeros]                                   ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Hex]                                     ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Letter]                                  ; load address of the line
  mov       esi, NUMBER                                         ; load the number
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
