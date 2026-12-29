;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fwrite                                                   ; writes bytes into a file

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "level.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Level:
  dd        7                                                   ; number to keep

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes the level into a file.
;
; @details rbx holds the file.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Write]                                   ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Level]                                        ; place 1: address in memory
  mov       esi, 4                                              ; place 2: bytes of one thing
  mov       edx, 1                                              ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fwrite wrt ..plt                                    ; write the number
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
