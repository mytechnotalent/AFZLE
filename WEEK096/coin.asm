;
; FILE: coin.asm
;
; DESCRIPTION:
; Makes the sound of a coin.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern InitAudioDevice                                          ; opens the sound card
extern IsKeyPressed                                             ; asks if a key was just pressed
extern LoadSoundFromWave                                        ; makes a sound from numbers
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern PlaySound                                                ; plays a sound
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

RATE                          equ 11025                         ; samples in one second
FIRST                         equ 2000                          ; samples of the deep tone

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Coin", 0                                           ; title of the window
Middle:
  dd        128.0                                               ; silence
Loud:
  dd        100.0                                               ; how far the wave goes up
Turn_Deep:
  dd        14.367                                              ; degrees for the deep tone
Turn_High:
  dd        21.5505                                             ; one and a half times as many
Text:
  db        "PRESS SPACE", 0                                    ; what to do

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Tone:
  resb      40                                                  ; the sound of raylib
Samples:
  resb      RATE                                                ; one second of samples

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays a coin when the space bar is pressed.
;
; @details First a deep tone, then one that is one and a half times as high.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  call      InitAudioDevice wrt ..plt                           ; open the sound card
  xor       ebx, ebx                                            ; begin with the first sample
.main_Sample:
  cvtsi2ss  xmm0, ebx                                           ; load its number
  movss     xmm1, [Turn_Deep]                                   ; expect the deep tone
  cmp       ebx, FIRST                                          ; is it still the deep one?
  jb        .main_Turn                                          ; yes, go on
  movss     xmm1, [Turn_High]                                   ; no, take the high one
.main_Turn:
  mulss     xmm0, xmm1                                          ; the angle of this sample
  call      Sine                                                ; a number from -1 to 1
  mulss     xmm0, [Loud]                                        ; as a loudness
  addss     xmm0, [Middle]                                      ; around silence
  cvttss2si eax, xmm0                                           ; one whole number
  lea       r10, [Samples]                                      ; load address of the room
  mov       [r10+rbx], al                                       ; store the sample
  inc       ebx                                                 ; go to the next one
  cmp       ebx, RATE                                           ; compare with one second
  jb        .main_Sample                                        ; repeat for all
  mov       dword [Sound_Wave], RATE                            ; number of samples
  mov       dword [Sound_Wave+4], RATE                          ; samples in one second
  mov       dword [Sound_Wave+8], 8                             ; one byte for each sample
  mov       dword [Sound_Wave+12], 1                            ; one loudspeaker
  lea       rax, [Samples]                                      ; load address of the samples
  mov       [Sound_Wave+16], rax                                ; store it
  sub       rsp, 32                                             ; room for the value
  lea       rdi, [Tone]                                         ; here the 40 bytes should go
  mov       rax, [Sound_Wave]                                   ; Linux wants all 24 bytes
  mov       [rsp], rax                                          ; on the stack
  mov       rax, [Sound_Wave+8]                                 ; load the next 8 bytes
  mov       [rsp+8], rax                                        ; on the stack
  mov       rax, [Sound_Wave+16]                                ; load the last 8 bytes
  mov       [rsp+16], rax                                       ; on the stack
  call      LoadSoundFromWave wrt ..plt                         ; make a sound of it
  add       rsp, 32                                             ; release the room
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       edi, ' '                                            ; load the key
  call      IsKeyPressed wrt ..plt                              ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Text                                          ; branch if it is
  sub       rsp, 48                                             ; room for the copy
  movups    xmm0, [Tone]                                        ; load the first 16 bytes
  movups    [rsp], xmm0                                         ; Linux wants a copy on the stack
  movups    xmm0, [Tone+16]                                     ; load the next 16 bytes
  movups    [rsp+16], xmm0                                      ; copy them
  mov       rax, [Tone+32]                                      ; load the last 8 bytes
  mov       [rsp+32], rax                                       ; copy them
  call      PlaySound wrt ..plt                                 ; play it
  add       rsp, 48                                             ; release the room
.main_Text:
  lea       rdi, [Text]                                         ; load address of the text
  mov       esi, 230                                            ; load X
  mov       edx, 185                                            ; load Y
  mov       ecx, 24                                             ; load the size
  mov       r8d, GREEN                                          ; load the color
  call      DrawText wrt ..plt                                  ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
