;
; FILE: grid.asm
;
; DESCRIPTION:
; A map with rows and columns in one long list.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 8                             ; places in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Map:
  db        "########"                                          ; row 0
  db        "#..#...#"                                          ; row 1
  db        "#..#...#"                                          ; row 2
  db        "#......#"                                          ; row 3
  db        "########"                                          ; row 4
Text:
  db        "column %d, row %d: %c", 10, 0                      ; line for one place

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads one place of the map.
;
; @details Every row above has WIDTH places. So row times WIDTH comes first.
;
; @param   edi  the column
; @param   esi  the row
; @retval  eax  the letter of the place
;
Tile_At:
.Tile_At_Load:
  imul      eax, esi, WIDTH                                     ; places in all rows above
  add       eax, edi                                            ; add the column
  lea       r10, [Map]                                          ; load address of the map
  movzx     eax, byte [r10+rax]                                 ; load the letter
  ret                                                           ; return to caller

;
; @brief   Shows one place of the map.
;
; @details It keeps both numbers over the call.
;
; @param   edi  the column
; @param   esi  the row
; @retval  None
;
Show_Tile:
.Show_Tile_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, edi                                            ; keep the column
  mov       r12d, esi                                           ; keep the row
  call      Tile_At                                             ; load the letter
  mov       ecx, eax                                            ; load the letter
  mov       edx, r12d                                           ; load the row
  mov       esi, ebx                                            ; load the column
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.Show_Tile_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for two places.
;
; @details The first one is a wall, the second one is free.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 3                                              ; column 3
  mov       esi, 2                                              ; row 2
  call      Show_Tile                                           ; show it
  mov       edi, 5                                              ; column 5
  mov       esi, 3                                              ; row 3
  call      Show_Tile                                           ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
