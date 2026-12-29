;
; FILE: colors.asm
;
; DESCRIPTION:
; Mixes colors out of red, green and blue.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Colors", 0                                         ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one column of one band.
;
; @details It uses the registers of main and goes to the next band.
;
; @param   ebx  brightness
; @param   r12d  color
; @param   r13d  number of the band
; @retval  r13d  number of the next band
;
Draw_Band:
.Draw_Band_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       edi, [rbx+rbx+64]                                   ; every column has 2 pixels
  imul      esi, r13d, 80                                       ; every band has 80 pixels
  add       esi, 45                                             ; the first one begins here
  mov       edx, 2                                              ; load the width
  mov       ecx, 70                                             ; load the height
  or        r12d, 0xFF000000                                    ; not transparent
  mov       r8d, r12d                                           ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the column
  inc       r13d                                                ; go to the next band
.Draw_Band_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws 256 columns, from black to a color.
;
; @details Four bands: red, green, blue and all three together.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
  xor       r13d, r13d                                          ; begin with band 0
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  xor       ebx, ebx                                            ; begin with brightness 0
.main_Column:
  mov       r12d, ebx                                           ; red is the lowest byte
  call      Draw_Band                                           ; band 0
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 8                                             ; green is byte 1
  call      Draw_Band                                           ; band 1
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 16                                            ; blue is byte 2
  call      Draw_Band                                           ; band 2
  imul      r12d, ebx, 0x010101                                 ; the same in all three bytes
  call      Draw_Band                                           ; band 3
  xor       r13d, r13d                                          ; back to the first band
  inc       ebx                                                 ; a little brighter
  cmp       ebx, 256                                            ; compare with the count
  jl        .main_Column                                        ; repeat for all
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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
