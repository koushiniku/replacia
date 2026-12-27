# SPDX-License-Identifier: MIT
#
# Makefile

.SUFFIXES:

SHELL	= /bin/sh
srcdir	= .

AR 	= ar65
AS 	= ca65
CC 	= cc65
LD 	= ld65
ASFLAGS	:= --cpu W65C02 -I $(HOME)/.local/share/cc65/asminc -g
CFLAGS	:= -t none -Ois --cpu 65C02 -I $(HOME)/.local/share/cc65/include -g
BYTES	= 32768

PROG	= minipro
FLASH	= SST39SF010A
ROM	= AT28C256
PICO	= picorom
PICONYM = bv6502

BASE	= test_replacia
LIB	:= $(BASE).lib
BIN	:= $(BASE).bin
MAP	:= $(BASE).map
CFG	:= $(BASE).cfg
EXTLIB 	:= $(HOME)/.local/share/cc65/lib/supervision.lib

INCS_S	:= $(wildcard *.inc)
SRCS_S	:= $(wildcard *.s)
#SRCS_S	:= $(filter-out crt0.s,$(wildcard *.s))
SRCS_C	:= $(wildcard *.c)
HDRS_C	:= $(wildcard *.h)

OBJS	:= $(SRCS_S:.s=.o) $(SRCS_C:.c=.o)
CASMS	:= $(SRCS_C:.c=.s)
LSTS	:= $(SRCS_S:.s=.lst)
DBG	:= $(BASE).dbg

.PHONY: all
all: $(BIN)

%.o: %.s $(INCS_S)
	$(AS) $(ASFLAGS) -l $(@:.o=.lst) -o $@ $<

%.s: %.c $(HDRS_C)
	$(CC) $(CFLAGS) $<

$(LIB): crt0.o $(EXTLIB)
	if [ ! -f $@ ]; then cp $(EXTLIB) $@; fi
	$(AR) d $@ $<

$(BIN): $(OBJS) $(LIB) $(CFG)
	$(LD) -C $(CFG) -m $(MAP) --dbgfile $(DBG) -o $@ $(filter-out $(CFG),$^)

.PHONY: flash
flash: $(BIN)
	$(PROG) -p $(FLASH) -w $<

.PHONY: picorom
picorom: $(BIN)
	$(PICO) reset $(PICONYM) low
	$(PICO) upload $(PICONYM) $(BIN) 1MBit
	$(PICO) reset $(PICONYM) z

.PHONY: clean
clean:
	rm -f $(LIB) $(OBJS) $(LSTS) $(MAP) $(BIN) $(DBG) $(CASMS)
