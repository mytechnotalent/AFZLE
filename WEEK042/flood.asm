;
; FILE: flood.asm
;
; DESCRIPTION:
; Solution: lets water flow through a room.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 11                            ; bytes in one row, with its end

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Map:
  db        "##########", 10                                    ; row 0
  db        "#...#....#", 10                                    ; row 1
  db        "#...#....#", 10                                    ; row 2
  db        "#...######", 10                                    ; row 3
  db        "#........#", 10                                    ; row 4
  db        "##########", 10                                    ; row 5
  db        0                                                   ; end of the map
Text:
  db        "%s", 0                                             ; the whole map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills one place and all places that can be reached from it.
;
; @details The walls and the water stop it.
;
; @param   rbx  address of the map
; @param   edi  place in the map
; @retval  None
;
Flood:
.Flood_Push_Registers:
  push      r12                                                 ; push r12 to the stack
  mov       r12d, edi                                           ; keep the place
  cmp       byte [rbx+r12], '.'                                 ; is it free floor?
  jne       .Flood_Pop_Registers                                ; no, nothing to do
  mov       byte [rbx+r12], '~'                                 ; fill it
.Flood_Neighbors:
  lea       edi, [r12-1]                                        ; the place to the left
  call      Flood                                               ; go there
  lea       edi, [r12+1]                                        ; the place to the right
  call      Flood                                               ; go there
  lea       edi, [r12-WIDTH]                                    ; the place above
  call      Flood                                               ; go there
  lea       edi, [r12+WIDTH]                                    ; the place below
  call      Flood                                               ; go there
.Flood_Pop_Registers:
  pop       r12                                                 ; pop r12 from the stack
  ret                                                           ; return to caller

;
; @brief   Begins at one place and shows the map.
;
; @details The room at the upper right stays dry.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Map]                                          ; load address of the map
  mov       edi, WIDTH+1                                        ; row 1, column 1
  call      Flood                                               ; let the water flow
  lea       rdi, [Text]                                         ; load address of the line
  mov       rsi, rbx                                            ; load address of the map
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
