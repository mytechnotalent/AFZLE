;
; FILE: header.asm
;
; DESCRIPTION:
; Reads the header and the directory of a WAD file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Load_File                                                ; loads a whole file into memory
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Head:
  db        "%.4s with %d lumps, directory at %d", 10, 0        ; first line
Form_Lump:
  db        "%-8.8s  place %5d  size %5d", 10, 0                ; one line for each lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows what is in a WAD file.
;
; @details It works with the bytes of the file, without any table.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Load_File                                           ; load all bytes
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  mov       rbx, rax                                            ; keep the address
  mov       r12d, [rbx+4]                                       ; load the number of lumps
  mov       r13d, [rbx+8]                                       ; load the place of the directory
  lea       rdi, [Form_Head]                                    ; load address of the line
  mov       rsi, rbx                                            ; the first four letters
  mov       edx, r12d                                           ; load the number
  mov       ecx, r13d                                           ; load the place
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the header
  add       r13, rbx                                            ; address of the first entry
.main_Next:
  lea       rdi, [Form_Lump]                                    ; load address of the line
  lea       rsi, [r13+8]                                        ; load address of the name
  mov       edx, [r13]                                          ; load the place of the lump
  mov       ecx, [r13+4]                                        ; load its size
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the lump
  add       r13, 16                                             ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
