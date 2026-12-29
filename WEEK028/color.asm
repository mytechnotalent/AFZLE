;
; FILE: color.asm
;
; DESCRIPTION:
; Puts a color together and takes it apart again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

RED                           equ 0x3D                          ; how much red
GREEN                         equ 0xFF                          ; how much green
BLUE                          equ 0x8B                          ; how much blue

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Color:
  db        "color %06X", 10, 0                                 ; line for the whole color
Text_Green:
  db        "green %02X", 10, 0                                 ; line for one part
Text_Dark:
  db        "dark  %06X", 10, 0                                 ; line for the darker color

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Packs three bytes into one number.
;
; @details Shifts move the parts, or joins them, and and takes one out.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
.main_Pack:
  mov       ebx, RED                                            ; load red
  shl       ebx, 8                                              ; make room for green
  or        ebx, GREEN                                          ; put green in
  shl       ebx, 8                                              ; make room for blue
  or        ebx, BLUE                                           ; put blue in
  lea       rdi, [Text_Color]                                   ; load address of the line
  mov       esi, ebx                                            ; load the color
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Unpack:
  lea       rdi, [Text_Green]                                   ; load address of the line
  mov       esi, ebx                                            ; copy the color
  shr       esi, 8                                              ; move green to the right
  and       esi, 0xFF                                           ; keep only green
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Dark:
  lea       rdi, [Text_Dark]                                    ; load address of the line
  mov       esi, ebx                                            ; copy the color
  shr       esi, 1                                              ; halve everything
  and       esi, 0x7F7F7F                                       ; remove bits from the neighbor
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
