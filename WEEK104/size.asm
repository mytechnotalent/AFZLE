;
; FILE: size.asm
;
; DESCRIPTION:
; Solution: measures a map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Load_Map                                                 ; loads all lists of a map
extern printf                                                   ; writes text on the screen
extern Vertex_List                                              ; all corners of the map

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../72-items/my_map.wad", 0                         ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Form_Size:
  db        "%d units wide, %d units deep", 10, 0               ; width and depth
Form_Fault:
  db        "This file has no MAP01.", 10, 0                    ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the outer corners of the map.
;
; @details Every corner may move one of the four edges.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       edi, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rsi+8]                                        ; load its name
.main_Open:
  mov       rdi, r12                                            ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
  mov       r10, [Vertex_List+List.items]                       ; begin with the first corner
  mov       r11d, [Vertex_List+List.count]                      ; load the number of corners
  movss     xmm0, [r10+Vertex.x]                                ; smallest X so far
  movaps    xmm1, xmm0                                          ; largest X so far
  movss     xmm2, [r10+Vertex.y]                                ; smallest Y so far
  movaps    xmm3, xmm2                                          ; largest Y so far
.main_Next:
  minss     xmm0, [r10+Vertex.x]                                ; is it smaller?
  maxss     xmm1, [r10+Vertex.x]                                ; is it larger?
  minss     xmm2, [r10+Vertex.y]                                ; is it smaller?
  maxss     xmm3, [r10+Vertex.y]                                ; is it larger?
  add       r10, Vertex_size                                    ; go to the next corner
  dec       r11d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
  subss     xmm1, xmm0                                          ; the width
  subss     xmm3, xmm2                                          ; the depth
  lea       rdi, [Form_Size]                                    ; load address of the line
  cvtss2si  esi, xmm1                                           ; load the width
  cvtss2si  edx, xmm3                                           ; load the depth
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the line
  jmp       .main_Pop_Registers                                 ; done
.main_Fault:
  lea       rdi, [Form_Fault]                                   ; load address of the text
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; say what is wrong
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
