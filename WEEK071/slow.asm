;
; FILE: slow.asm
;
; DESCRIPTION:
; A clock that runs at half speed.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern sprintf                                                  ; writes text into memory
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Clock", 0                                          ; title of the window
Form:
  db        "%d seconds", 0                                     ; line for the number
Slow:
  dd        0.5                                                 ; half of the speed
Seconds:
  dd        0.0                                                 ; seconds since the start

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Written:
  resb      32                                                  ; room for the finished line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the seconds of all pictures.
;
; @details Step comes from the engine. It is the time of one picture.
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
  movss     xmm0, [Seconds]                                     ; load the seconds so far
  movss     xmm1, [Step]                                        ; load the time of this picture
  mulss     xmm1, [Slow]                                        ; take only half of it
  addss     xmm0, xmm1                                          ; add it
  movss     [Seconds], xmm0                                     ; store them
  cvttss2si edx, xmm0                                           ; only whole seconds
  lea       rdi, [Written]                                      ; load address of the room
  lea       rsi, [Form]                                         ; load address of the form
  call      sprintf wrt ..plt                                   ; write the line into memory
  lea       rdi, [Written]                                      ; load address of the text
  mov       esi, 230                                            ; load X
  mov       edx, 180                                            ; load Y
  mov       ecx, 30                                             ; load the size
  mov       r8d, WHITE                                          ; load the color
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
