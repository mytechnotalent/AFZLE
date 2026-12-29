;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "best.dat", 0                                       ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Best:
  dd        90                                                  ; number to keep
Again:
  dd        0                                                   ; number from the file
Text:
  db        "score %d", 10, 0                                   ; line for the number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should write 90 and read it again.
;
; @details The library keeps the bytes in a buffer first.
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
  cmp       rax, 0                                              ; did it work?
  je        .main_Pop_Registers                                 ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Best]                                         ; place 1: address in memory
  mov       esi, 4                                              ; place 2: bytes of one thing
  mov       edx, 1                                              ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fwrite wrt ..plt                                    ; write the number
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open it for reading
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Again]                                        ; place 1: address in memory
  mov       esi, 4                                              ; place 2: bytes of one thing
  mov       edx, 1                                              ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read the number
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Again]                                        ; load the number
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
