;
; FILE: arena.asm
;
; DESCRIPTION:
; Solution: a heap for one level of a game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Used:
  dd        0                                                   ; bytes that are used already
Text_Used:
  db        "level %d: %d bytes used", 10, 0                    ; line for one level

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a room from the big block.
;
; @details It only moves one address on. Every room begins at a multiple of 16.
;
; @param   edi  how many bytes
; @retval  rax  address of the room, or 0 if the block is full
;
Give:
.Give_Round:
  lea       eax, [rdi+15]                                       ; expect a rest
  and       eax, ~15                                            ; round up to a multiple of 16
  mov       r10d, [Used]                                        ; load how much is used
  add       eax, r10d                                           ; add the new room
  cmp       eax, SIZE                                           ; does it fit?
  ja        .Give_Full                                          ; no, the block is full
  mov       [Used], eax                                         ; keep the new end
  lea       rax, [Block]                                        ; load address of the block
  add       rax, r10                                            ; the room begins at the old end
  ret                                                           ; return to caller
.Give_Full:
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller

;
; @brief   Loads three levels, one after the other.
;
; @details At the end of a level everything is free at once.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, 1                                              ; begin with level 1
.main_Level:
  imul      r12d, ebx, 2                                        ; two enemies more in each level
.main_Enemy:
  mov       edi, 24                                             ; load the size of one enemy
  call      Give                                                ; ask for a room
  dec       r12d                                                ; one enemy less
  jnz       .main_Enemy                                         ; repeat for all
  mov       esi, ebx                                            ; load the level
  mov       edx, [Used]                                         ; load how much is used
  lea       rdi, [Text_Used]                                    ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       dword [Used], 0                                     ; forget the whole level
  inc       ebx                                                 ; go to the next level
  cmp       ebx, 3                                              ; compare with the last one
  jle       .main_Level                                         ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
