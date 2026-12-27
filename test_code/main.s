        .import _term_cgetc, _term_cputc
        .export _main


        .code

_main:
        cli
@loop:
        jsr     _term_cgetc
        jsr     _term_cputc
        bra     @loop
