;
; FILE: blink.asm
;
; DESCRIPTION:
; Solution: a text that blinks twice per second.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern GetTime                                                  ; gives the seconds since the start
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Blink", 0                                          ; title of the window
Text:
  db        "PRESS SPACE", 0                                    ; text of the title
Twice:
  dq        4.0                                                 ; four changes per second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the text only half of the time.
;
; @details The lowest bit of the count says on or off.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  call      GetTime wrt ..plt                                   ; seconds since the start
  mulsd     xmm0, [Twice]                                       ; count the changes
  cvttsd2si eax, xmm0                                           ; as a whole number
  test      eax, 1                                              ; is it odd?
  jnz       .main_Show                                          ; yes, show nothing
  lea       rdi, [Text]                                         ; load address of the text
  mov       esi, 180                                            ; column
  mov       edx, 180                                            ; row
  mov       ecx, 40                                             ; size of the letters
  mov       r8d, GREEN                                          ; color
  call      DrawText wrt ..plt                                  ; draw the text
.main_Show:
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
