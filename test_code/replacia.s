; SPDX-License-Identifier: MIT
;
; replacia.s

        .include "test_replacia.inc"

        .export _term_kbhit, _term_cgetc, _term_cputc

        .constructor    replacia_init
        .destructor     replacia_done
        .interruptor    replacia_irq

        .struct dev
                .org    $7F80
                csr     .byte
                data    .byte
        .endstruct

CSR_IRQ_EN      = 0
CSR_DCD_N       = 4
CSR_DSR_N       = 5
CSR_RXF_N       = 6
CSR_TXE_N       = 7

        .zeropage
rx_rp:          .res    1
rx_wp:          .res    1

        .bss
                .align  256
rx_buf:         .res    256

        .segment "STARTUP"

; constructor
replacia_init:
        lda     #SETBIT(CSR_IRQ_EN)     ; enable the rx interrupt
        sta     dev::csr
        stz     rx_rp           ; init the rx buffer pointers
        stz     rx_wp
        rts

        .code

; destructor
replacia_done:
        stz     dev::csr        ; disable the interrupt
        rts

; interrupt handler
replacia_irq:
        bit     dev::csr
        bvs     @notmine        ; no rx data
; read until the data stops or rx_buf is full
@loop:
        ldy     rx_wp
        iny
        cpy     rx_rp
        beq     @full
        dey
        lda     dev::data
        sta     rx_buf,Y
        inc     rx_wp
        bit     dev::csr        ; keep reading if more data exists
        bvc     @loop
        sec                     ; return value
        rts
@notmine:
        clc                     ; return value
        rts
@full:
        stz     dev::csr        ; disable the interrupt until there's room
        sec                     ; return value
        rts

; checks for a character in the buffer
_term_kbhit:
        lda     rx_wp
        sec
        sbc     rx_rp
        ldx     #0
        rts

; returns a character from the buffer. waits if empty.
_term_cgetc:
@retry:
        ldy     rx_rp
        cpy     rx_wp
        beq     @empty
        lda     rx_buf,Y
        inc     rx_rp
        ldx     #0
        rts
@empty:
        lda     #SETBIT(CSR_IRQ_EN)     ; re-enable interrupts
        sta     dev::csr
        wai                     ; wait for an interrupt
        bra     @retry

; transmits a character
_term_cputc:
        bit     dev::csr
        bmi     _term_cputc     ; poll until there's room
        sta     dev::data
        rts
