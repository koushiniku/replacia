; SPDX-License-Identifier: MIT
;
; crt0.s

        .include "test_replacia.inc"

        .export _exit, _stop, _wait
        .export initirq, doneirq
        .import _main
        .export __STARTUP__ : absolute = 1
        .import __RAM_START__, __RAM_SIZE__
        .import copydata, zerobss, initlib, donelib, callirq

        .segment "VECTORS"
        .addr   _nmi_int
        .addr   _init
        .addr   _irq_int

        .segment "STARTUP"
_init:
        ldx     #$FF
        txs
        cld
        lda     #<(__RAM_START__ + __RAM_SIZE__)
        sta     c_sp
        lda     #>(__RAM_START__ + __RAM_SIZE__)
        sta     c_sp + 1
        jsr     zerobss
        jsr     copydata
        jsr     initlib
        jsr     _main

        .code

_irq_int:
        pha
        phx
        phy
        tsx
        inx
        inx
        lda     $100, X
        and     #$10
        bne     _stop
        jsr     callirq
        ply
        plx
        pla
_nmi_int:
        rti

_exit:
        jsr     donelib
_stop:
        sei
        stp

_wait:
        cli
        wai
initirq:
doneirq:
        rts
