#
# Makefile for the input core drivers.
#

# Each configuration option enables a list of files.
obj-$(CONFIG_TOUCHSCREEN_IST3026C)  += ist30xx.o ist30xxb/ ist30xxc/

# Target-board conditionals apply only to this transplanted driver.
subdir-ccflags-y += -DCONFIG_MACH_VIVALTO5MVE3G -DCONFIG_MACH_VIVALTO3MVEML3G
