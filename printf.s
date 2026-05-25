#
#	Name:	Patel,Neil
#	Homework:	2
#	Due:	4/22/24
#	Course:	cs-2640-01-sp24
#
#	Description:
#		An implementation of the printf command from C/C++ into MIPS Assembly language
#

	.data
title:	.asciiz	"printf by N. Patel\n\n"

format:	.asciiz	"%s and %s are in indices %d and %d respectively, while the %s is %d%% full. %g This sentence should not print."
format2:	.asciiz	"%s and %s are in indices %d and %d respectively, while the %s is %d%% full. This sentence should print.\n"
format3:	.asciiz	"This is incorrect: number is %d\n"

str1:	.asciiz	"This"
str2:	.asciiz	"that"
str3:	.asciiz	"array"

	.text
main:
	la	$a0,title
	li	$v0,4
	syscall

	la	$a0,format		#tests if printf can handle multiple different placeholders, I test all types here including the unrecognized one.
	li	$a1,31
	addiu	$sp,$sp,-4		#pushes 31 to stack
	sw	$a1,($sp)
	la	$a2,str3
	addiu	$sp,$sp,-4
	sw	$a2,($sp)			#"array" in stack
	li	$a3,4
	addiu	$sp,$sp,-4
	sw	$a3,($sp)			#4 in stack
	li	$t0,2
	addiu	$sp,$sp,-4
	sw	$t0,($sp)			#2 in stack
	la	$t1,str2
	addiu	$sp,$sp,-4
	sw	$t1,($sp)			#"that" in stack
	la	$t2,str1
	addiu	$sp,$sp,-4
	sw	$t2,($sp)			#"this" in stack
	jal	printf
	la	$a0,'\n'
	li	$v0,11
	syscall

	la	$a0,format2		#tests if printf can handle multiple different placeholders excluding unrecognized placeholders
	li	$a1,31
	addiu	$sp,$sp,-4		#pushes 31 to stack
	sw	$a1,($sp)
	la	$a2,str3
	addiu	$sp,$sp,-4
	sw	$a2,($sp)			#"array" in stack
	li	$a3,4
	addiu	$sp,$sp,-4
	sw	$a3,($sp)			#4 in stack
	li	$t0,2
	addiu	$sp,$sp,-4
	sw	$t0,($sp)			#2 in stack
	la	$t1,str2
	addiu	$sp,$sp,-4
	sw	$t1,($sp)			#"that" in stack
	la	$t2,str1
	addiu	$sp,$sp,-4
	sw	$t2,($sp)			#"this" in stack
	jal	printf

	la	$a0,format3		#tests how printf reacts to a cstring being used with a %d placeholder
	la	$a1,str1			#"This" in stack
	addiu	$sp,$sp,-4
	sw	$a1,($sp)
	jal	printf
	li	$v0,10			#end
	syscall


# string returnstr = printf(cstring format, placeholders)
#
# parameter:
# 	a0: format string
#	others: other data stored into stack
# return:
# 	v0: it prints the format string with all the placeholders being matched to a value from stack
#
printf:
	move	$t0,$a0			#iterate through the format string
	addiu	$t1,$sp,-4		#save a0(format) in stack
	sw	$a0,($t1)
	lb	$t2,($t0)			#take one character byte from the format
while:	beqz	$t2,endw			#terminate this whole loop once zero byte is reached
	bne	$t2,'%',else		#if this isn't a % we simply branch to print the byte, checks if this is a placeholder
	addiu	$t0,$t0,1
	lb	$t2,($t0)			#this lets me iterate throughout string
percentagecase:				#switch case structure
	bne	$t2,'%',cases		#if we don't branch, we print out "%", this is for %% case
	move	$a0,$t2
	li	$v0,11
	syscall
	addiu	$t0,$t0,1
	lb	$t2,($t0)			#next byte
	b	while			#break iteration and start over again
cases:	bne	$t2,'s',cased		#this is for printing string which is represented by %s
	lw	$a0,($sp)			#pop from stack
	addiu	$sp,$sp,4
	li	$v0,4
	syscall
	addiu	$t0,$t0,1
	lb	$t2,($t0)			#next byte
	b	while			#break from iteration
cased:	bne	$t2,'d',default		#for case %d, this prints an integer from stack
	lw	$a0,($sp)
	addiu	$sp,$sp,4			#popped from stack
	li	$v0,1
	syscall
	addiu	$t0,$t0,1
	lb	$t2,($t0)			#next byte
	b	while			#break iteration
default:	la	$a0,'?'			#default case if placeholder is unrecognized
	li	$v0,11
	syscall				#print "?" and whatever letter is after %
	move	$a0,$t2
	li	$v0,11
	syscall
	b	endw			#ends loop entirely
else:	move	$a0,$t2			#for regular characters not meant to be placeholders or unrecognized
	li	$v0,11
	syscall				#print character
	addiu	$t0,$t0,1
	lb	$t2,($t0)			#next byte
	b	while			#loop back
endw:	lw	$a0,($t1)			#pop original a0 from stack
	sw	$zero,($t1)		#a0s value is no longer in stack
	jr	$ra			#return to main