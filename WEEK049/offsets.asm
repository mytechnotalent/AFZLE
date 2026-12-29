;
; FILE: offsets.asm
;
; DESCRIPTION:
; Names for the parts of a struct.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Robot:
  dd        4, 7, 50, 2                                         ; column, row, health, speed
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for the robot
Text_Size:
  db        "size %d", 10, 0                                    ; line for the size

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads three parts of one enemy.
;
; @details rbx is the address of the enemy.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Robot]                                        ; load address of the enemy
  mov       esi, [rbx+Enemy.x]                                  ; load the column
  mov       edx, [rbx+Enemy.y]                                  ; load the row
  mov       ecx, [rbx+Enemy.health]                             ; load the health
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Size]                                    ; load address of the line
  mov       esi, Enemy_size                                     ; load the size of one enemy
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
