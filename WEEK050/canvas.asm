;
; FILE: canvas.asm
;
; DESCRIPTION:
; Solution: a picture made of letters in its own page.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern mmap                                                     ; gives pages of memory
extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
READ_WRITE                    equ 3                             ; reading and writing are allowed
PRIVATE                       equ 0x22                          ; belongs to us, and to no file
WIDTH                         equ 9                             ; places in a row, and its end
HEIGHT                        equ 4                             ; rows

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   edi  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, edi                                            ; place 2: how many bytes
  xor       edi, edi                                            ; place 1: any address is good
  mov       edx, READ_WRITE                                     ; place 3: what is allowed
  mov       ecx, PRIVATE                                        ; place 4: what kind of memory
  mov       r8d, -1                                             ; place 5: no file
  xor       r9d, r9d                                            ; place 6: begin at 0
  call      mmap wrt ..plt                                      ; ask Linux
.Get_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws a box into the page and shows it.
;
; @details The empty page is the paper.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  xor       r10d, r10d                                          ; begin at place 0
.main_Paper:
  mov       byte [rbx+r10], '.'                                 ; draw one empty place
  inc       r10d                                                ; go to the next place
  cmp       r10d, WIDTH*HEIGHT                                  ; compare with the whole picture
  jl        .main_Paper                                         ; repeat for all
.main_Ends:
  mov       r10d, WIDTH-1                                       ; begin with the end of row 0
.main_End:
  mov       byte [rbx+r10], 10                                  ; end the row
  add       r10d, WIDTH                                         ; go to the next row
  cmp       r10d, WIDTH*HEIGHT                                  ; compare with the whole picture
  jl        .main_End                                           ; repeat for all rows
.main_Box:
  mov       byte [rbx+WIDTH*1+3], '#'                           ; column 3, row 1
  mov       byte [rbx+WIDTH*1+4], '#'                           ; column 4, row 1
  mov       byte [rbx+WIDTH*2+3], '#'                           ; column 3, row 2
  mov       byte [rbx+WIDTH*2+4], '#'                           ; column 4, row 2
.main_Show:
  mov       rdi, rbx                                            ; load address of the picture
  call      puts wrt ..plt                                      ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
