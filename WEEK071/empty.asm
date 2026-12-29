;
; FILE: empty.asm
;
; DESCRIPTION:
; The smallest program with our engine.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
Hello:
  db        "Here will be a world", 0                           ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens a window with the engine and writes a line.
;
; @details Four calls are enough for the whole life of a window.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  lea       rdi, [Hello]                                        ; load address of the text
  mov       esi, 190                                            ; load X
  mov       edx, 190                                            ; load Y
  mov       ecx, 24                                             ; load the size
  mov       r8d, GREEN                                          ; load the color
  call      DrawText wrt ..plt                                  ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
