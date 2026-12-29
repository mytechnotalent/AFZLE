;
; FILE: sound.asm
;
; DESCRIPTION:
; Turns the sounds of the WAD into sound.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern FileExists                                               ; asks if a file is there
extern Find_Lump                                                ; finds a lump by its name
extern InitAudioDevice                                          ; opens the sound card
extern LoadMusicStream                                          ; opens a music file
extern LoadSoundFromWave                                        ; makes a sound from numbers
extern PlayMusicStream                                          ; starts the music
extern PlaySound                                                ; plays a sound
extern SetMusicVolume                                           ; sets how loud the music is
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern UpdateMusicStream                                        ; fills the next piece of music

global Sound_Wave                                               ; samples as raylib wants them
global Read_Sound                                               ; reads the samples of a sound
global Load_Sounds                                              ; loads all sounds
global Play_Sound                                               ; plays a sound
global Load_Song                                                ; opens the music and starts it
global Step_Sounds                                              ; plays what was asked for

SOUND_COUNT                   equ 10                            ; number of sounds

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     8                                                   ; begin at a multiple of 8
Sound_Names:
  dq        "DSPISTOL"                                          ; a shot of the pistol
  dq        "DSSHOTGN"                                          ; a shot of the shotgun
  dq        "DSDOROPN"                                          ; a door opens
  dq        "DSPSTART"                                          ; a lift moves
  dq        "DSITEMUP"                                          ; the player takes an item
  dq        "DSPLPAIN"                                          ; the player is hurt
  dq        "DSPOPAIN"                                          ; an enemy is hurt
  dq        "DSPODTH1"                                          ; an enemy falls
  dq        "DSSWTCHN"                                          ; a switch clicks
  dq        "DSCLAW"                                            ; an enemy bites
Music_Volume:
  dd        0.35                                                ; quieter than the sounds

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Sounds:
  resb      SOUND_COUNT*40                                      ; raylib needs 40 bytes for each
Sound_Wave:
  resq      3                                                   ; count, rate, bits and address
Song:
  resb      64                                                  ; the music of raylib
Song_There:
  resd      1                                                   ; 1 if there is music

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the samples of a sound.
;
; @details Eight bytes come first: kind, rate and number of samples.
;
; @param   rdi  name, packed
; @retval  eax  1 if it worked, else 0
;
Read_Sound:
.Read_Sound_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Read_Sound_Pop_Registers                           ; branch if not, eax is 0
  cmp       dword [rax+Lump.size], 8                            ; is there a header?
  jb        .Read_Sound_Bad                                     ; branch if not
  mov       r11d, [rax+Lump.size]                               ; load the size
  mov       r10, [rax+Lump.address]                             ; load the address
  cmp       word [r10], 3                                       ; is it the kind that we know?
  jne       .Read_Sound_Bad                                     ; branch if not
  mov       eax, [r10+4]                                        ; load the number of samples
  sub       r11d, 8                                             ; so many bytes follow
  cmp       eax, r11d                                           ; does the number fit?
  ja        .Read_Sound_Bad                                     ; branch if not
  mov       [Sound_Wave], eax                                   ; number of samples
  movzx     eax, word [r10+2]                                   ; load the samples per second
  mov       [Sound_Wave+4], eax                                 ; store them
  mov       dword [Sound_Wave+8], 8                             ; one byte for each sample
  mov       dword [Sound_Wave+12], 1                            ; one loudspeaker
  add       r10, 8                                              ; the samples follow
  mov       [Sound_Wave+16], r10                                ; store their address
  mov       eax, 1                                              ; it worked
  jmp       .Read_Sound_Pop_Registers                           ; done
.Read_Sound_Bad:
  xor       eax, eax                                            ; it did not work
.Read_Sound_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Loads all sounds.
;
; @details A sound that is missing just stays quiet.
;
; @param   None
; @retval  None
;
Load_Sounds:
.Load_Sounds_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      InitAudioDevice wrt ..plt                           ; open the sound card
  xor       r12d, r12d                                          ; begin with sound 0
  lea       rbx, [Sounds]                                       ; load address of the table
.Load_Sounds_Next:
  lea       r10, [Sound_Names]                                  ; load address of the names
  mov       rdi, [r10+r12*8]                                    ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .Load_Sounds_Skip                                   ; branch if not
  mov       rdi, rbx                                            ; here the 40 bytes should go
  mov       rax, [Sound_Wave]                                   ; Linux wants all 24 bytes
  mov       [rsp], rax                                          ; on the stack
  mov       rax, [Sound_Wave+8]                                 ; load the next 8 bytes
  mov       [rsp+8], rax                                        ; on the stack
  mov       rax, [Sound_Wave+16]                                ; load the last 8 bytes
  mov       [rsp+16], rax                                       ; on the stack
  call      LoadSoundFromWave wrt ..plt                         ; make a sound of it
.Load_Sounds_Skip:
  add       rbx, 40                                             ; go to the next sound
  inc       r12d                                                ; count it
  cmp       r12d, SOUND_COUNT                                   ; compare with their number
  jb        .Load_Sounds_Next                                   ; repeat for all
.Load_Sounds_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays a sound.
;
; @details It doesn't wait. The sound card works beside us.
;
; @param   edi  number of the sound
; @retval  None
;
Play_Sound:
.Play_Sound_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  imul      edi, edi, 40                                        ; bytes before this sound
  lea       r10, [Sounds]                                       ; load address of the table
  add       rdi, r10                                            ; address of this sound
  cmp       qword [rdi], 0                                      ; is it there?
  je        .Play_Sound_Pop_Registers                           ; branch if not
  movups    xmm0, [rdi]                                         ; load the first 16 bytes
  movups    [rsp], xmm0                                         ; Linux wants a copy on the stack
  movups    xmm0, [rdi+16]                                      ; load the next 16 bytes
  movups    [rsp+16], xmm0                                      ; copy them
  mov       rax, [rdi+32]                                       ; load the last 8 bytes
  mov       [rsp+32], rax                                       ; copy them
  call      PlaySound wrt ..plt                                 ; play it
.Play_Sound_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Opens the music and starts it.
;
; @details Without the file the game is just quiet.
;
; @param   rdi  name of the file
; @retval  None
;
Load_Song:
.Load_Song_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 64                                             ; reserve space on the stack
  mov       rbx, rdi                                            ; keep the name
  call      FileExists wrt ..plt                                ; is the file there?
  test      al, al                                              ; is the answer no?
  jz        .Load_Song_Pop_Registers                            ; branch if it is
  lea       rdi, [Song]                                         ; here the 56 bytes should go
  mov       rsi, rbx                                            ; load the name
  call      LoadMusicStream wrt ..plt                           ; open it
  mov       dword [Song_There], 1                               ; there is music now
  call      Copy_Song                                           ; raylib wants a copy
  call      PlayMusicStream wrt ..plt                           ; start it
  call      Copy_Song                                           ; raylib wants a copy
  movss     xmm0, [Music_Volume]                                ; load how loud it is
  call      SetMusicVolume wrt ..plt                            ; set it
.Load_Song_Pop_Registers:
  add       rsp, 64                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays what was asked for.
;
; @details One bit stands for one sound. The music gets its next piece.
;
; @param   None
; @retval  None
;
Step_Sounds:
.Step_Sounds_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 64                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with sound 0
.Step_Sounds_Next:
  bt        [Sounds_Wanted], ebx                                ; was it asked for?
  jnc       .Step_Sounds_Skip                                   ; branch if not
  mov       edi, ebx                                            ; load the number
  call      Play_Sound                                          ; play it
.Step_Sounds_Skip:
  inc       ebx                                                 ; go to the next sound
  cmp       ebx, SOUND_COUNT                                    ; compare with their number
  jb        .Step_Sounds_Next                                   ; repeat for all
  mov       dword [Sounds_Wanted], 0                            ; all were played
  cmp       dword [Song_There], 0                               ; is there music?
  je        .Step_Sounds_Pop_Registers                          ; branch if not
  call      Copy_Song                                           ; raylib wants a copy
  call      UpdateMusicStream wrt ..plt                         ; give it the next piece
.Step_Sounds_Pop_Registers:
  add       rsp, 64                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Copies the music to the stack of its caller.
;
; @details The return address lies between, so 8 bytes more.
;
; @param   None
; @retval  rcx  address of the copy
;
Copy_Song:
.Copy_Song_Start:
  lea       rcx, [rsp+8]                                        ; at the start of the free room
  movups    xmm0, [Song]                                        ; load 16 bytes
  movups    [rcx], xmm0                                         ; copy them
  movups    xmm0, [Song+16]                                     ; load 16 bytes
  movups    [rcx+16], xmm0                                      ; copy them
  movups    xmm0, [Song+32]                                     ; load 16 bytes
  movups    [rcx+32], xmm0                                      ; copy them
  mov       rax, [Song+48]                                      ; load the last 8 bytes
  mov       [rcx+48], rax                                       ; copy them
  ret                                                           ; return to caller

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
