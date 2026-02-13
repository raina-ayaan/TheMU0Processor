            ORG &000
;Implemented a piano on the board
;Done by Ayaan on 28 Nov 2025

; ---------- I/O addresses ----------
KEYPAD      EQU &FF2          ; keypad input
BUZZER      EQU &FFD          ; buzzer control (programmable mode)
BUSY        EQU &FF3          ; buzzer busy flag 
LED         EQU &FFF

buzzGreen   LDA GREEN
            STA LED
; ---------- Main loop ----------
main        LDA KEYPAD        ; read current keypad state
            STA currKeys
            ; If no key is pressed, clear oldKeys and loop
            LDA currKeys
            JNE someKey       ; if ACC is not 0, means at least one key is pressed
            LDA zero
            STA oldKeys       ; remember "no key"
            LDA BUSY
            JNE buzzGreen
            LDA RED
            STA LED
            JMP main

someKey     ; A key is currently pressed

            ; Check if this is a new press (oldKeys == 0)
            LDA oldKeys
            JNE notFirst      ; if oldKeys isnt 0, key was already down

            ; -------- New key press detected --------
            ; Wait for buzzer to be ready
waitBusy    LDA BUSY          
            JNE waitBusy      ; if non-zero: still playing, wait
            ; To check check which key is pressed
            JMP decodeKey

notFirst    ; Key held from before – dont retrigger note
            JMP afterFirst

; ---------- Decode the key and assign note to accumulator ----------

decodeKey
; Key 0?
            LDA currKeys
            SUB key0Mask
            JNE key1
            LDA note0         ; key 0 - note C5 
            JMP playNote

key1        LDA currKeys
            SUB key1Mask
            JNE key2
            LDA note1         ; key 1 - C#5
            JMP playNote

key2        LDA currKeys
            SUB key2Mask
            JNE key3
            LDA note2         ; key 2 - D5
            JMP playNote

key3        LDA currKeys
            SUB key3Mask
            JNE key4
            LDA note3         ; key 3 - D#5
            JMP playNote

key4        LDA currKeys
            SUB key4Mask
            JNE key5
            LDA note4         ; key 4 - E5
            JMP playNote

key5        LDA currKeys
            SUB key5Mask
            JNE key6
            LDA note5         ; key 5 - F5
            JMP playNote

key6        LDA currKeys
            SUB key6Mask
            JNE key7
            LDA note6         ; key 6 - F#5
            JMP playNote

key7        LDA currKeys
            SUB key7Mask
            JNE key8
            LDA note7         ; key 7 - G5
            JMP playNote

key8        LDA currKeys
            SUB key8Mask
            JNE key9
            LDA note8         ; key 8 - G#5
            JMP playNote

key9        LDA currKeys
            SUB key9Mask
            JNE keyA
            LDA note9         ; key 9 - A5
            JMP playNote

keyA        LDA currKeys
            SUB keyAMask
            JNE keyB
            LDA noteA         ; key A - A#5
            JMP playNote

keyB        LDA currKeys
            SUB keyBMask
            JNE keyC
            LDA noteB         ; key B - B5
            JMP playNote

; higher octave

keyC        LDA currKeys
            SUB keyCMask
            JNE keyD
            LDA noteC         ; key C - C6
            JMP playNote

keyD        LDA currKeys
            SUB keyDMask
            JNE keyE
            LDA noteD         ; key D - D6
            JMP playNote

keyE        LDA currKeys
            SUB keyEMask
            JNE keyF
            LDA noteE         ; key E - E6
            JMP playNote

keyF        LDA currKeys
            SUB keyFMask
            JNE noMatch
            LDA noteF         ; key F - G6
            JMP playNote

noMatch     ; else
            JMP afterFirst

; ---------- Play note ----------
playNote    STA BUZZER        ; send note to buzzer 

; ---------- Update oldKeys and loop ----------
afterFirst  LDA currKeys
            STA oldKeys       ; remember current key state
            JMP main          ; repeat 


 

; Data Definitions


            ORG &100          

zero        DEFW &0000
oldKeys     DEFW &0000        ; previous keypad reading
currKeys    DEFW &0000        ; current keypad reading

; Key bit masks for keypad (&FF2)
key0Mask    DEFW 0b0000000000000001        ; key 0
key1Mask    DEFW 0b0000000000000010        ; key 1
key2Mask    DEFW 0b0000000000000100        ; key 2
key3Mask    DEFW 0b0000000000001000        ; key 3
key4Mask    DEFW 0b0000000000010000        ; key 4
key5Mask    DEFW 0b0000000000100000        ; key 5
key6Mask    DEFW 0b0000000001000000        ; key 6
key7Mask    DEFW 0b0000000010000000        ; key 7
key8Mask    DEFW 0b0000000100000000        ; key 8
key9Mask    DEFW 0b0000001000000000        ; key 9
keyAMask    DEFW 0b0000010000000000        ; key A
keyBMask    DEFW 0b0000100000000000        ; key B
keyCMask    DEFW 0b0001000000000000        ; key C
keyDMask    DEFW 0b0010000000000000        ; key D
keyEMask    DEFW 0b0100000000000000        ; key E
keyFMask    DEFW 0b1000000000000000        ; key F

;Buzzer note values

note0       DEFW 0b1000010101010000        ; key 0 - C5  
note1       DEFW 0b1000010101010001        ; key 1 - C#5  
note2       DEFW 0b1000010101010010        ; key 2 - D5  
note3       DEFW 0b1000010101010011        ; key 3 - D#5  
note4       DEFW 0b1000010101010100        ; key 4 - E5   
note5       DEFW 0b1000010101010101        ; key 5 - F5   
note6       DEFW 0b1000010101010110        ; key 6 - F#5  
note7       DEFW 0b1000010101010111        ; key 7 - G5   
note8       DEFW 0b1000010101011000        ; key 8 - G#5  
note9       DEFW 0b1000010101011001        ; key 9 - A5   
noteA       DEFW 0b1000010101011010        ; key A - A#5  
noteB       DEFW 0b1000010101011011        ; key B - B5   

;next octave

noteC       DEFW 0b1000010101100000        ; key C - C6   
noteD       DEFW 0b1000010101100010        ; key D - D6   
noteE       DEFW 0b1000010101100100        ; key E - E6   
noteF       DEFW 0b1000010101100111        ; key F - G6 

;LED SEQUENCES
RED         DEFW 0b0000000000001000
GREEN       DEFW 0b0000000000010000


