;
; FILE: enemies.asm
;
; DESCRIPTION:
; Three enemies in one list.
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
Enemies:
  dd        4, 7, 50, 2                                         ; enemy 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; enemy 1
  dd        1, 5, 80, 3                                         ; enemy 2
Enemies_End:
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for one enemy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Subtracts damage from one enemy.
;
; @details It gets an address, so it works for every enemy.
;
; @param   rdi  address of the enemy
; @param   esi  the damage
; @retval  eax  the health that is left
;
Hurt:
.Hurt_Calculate:
  mov       eax, [rdi+Enemy.health]                             ; load the health
  sub       eax, esi                                            ; subtract the damage
  jns       .Hurt_Store                                         ; branch if it is not below 0
  xor       eax, eax                                            ; stop at 0
.Hurt_Store:
  mov       [rdi+Enemy.health], eax                             ; store the new health
  ret                                                           ; return to caller

;
; @brief   Shows all enemies.
;
; @details rbx goes from one enemy to the next. Its size is the step.
;
; @param   None
; @retval  None
;
Show_Enemies:
.Show_Enemies_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Enemies]                                      ; load address of the first enemy
.Show_Enemies_Next:
  mov       esi, [rbx+Enemy.x]                                  ; load the column
  mov       edx, [rbx+Enemy.y]                                  ; load the row
  mov       ecx, [rbx+Enemy.health]                             ; load the health
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show one enemy
  add       rbx, Enemy_size                                     ; go to the next enemy
  lea       rax, [Enemies_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .Show_Enemies_Next                                  ; repeat for all
.Show_Enemies_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Hurts enemy 1 and shows all.
;
; @details The address is the start plus the number times the size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Enemies+1*Enemy_size]                         ; load address of enemy 1
  mov       esi, 35                                             ; load the damage
  call      Hurt                                                ; hurt it
  call      Show_Enemies                                        ; show all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
