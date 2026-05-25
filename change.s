#
#	Name:	Patel,Neil
#	Project:	1
#	Due:	3/1/24
#	Course:	cs-2640-01-sp24
#
#	Description:
#		A program that outputs what and how many coins are outputted by an input representing the receipt and tendered amount
#
	.data
receipt:	.ascii	"Change by N. Patel\n\n"
	.asciiz	"Enter the receipt amount? "

tender:	.asciiz	"Enter the amount tendered? "

quart:	.asciiz	"\nQuarter:	"

dime:	.asciiz	"\nDime:	"

nickel:	.asciiz	"\nNickel:	"

penny:	.asciiz	"\nPenny:	"

	.text
main:
	la	$a0,receipt
	li	$v0,4
	syscall
	li	$v0,5
	syscall
	move	$t0,$v0		#t0 equals the price(receipt).
	la	$a0,tender
	li	$v0,4
	syscall
	li	$v0,5
	syscall
	move	$t1,$v0		#t1 equals the amount tendered
	sub	$t0,$t1,$t0	#total change
	la	$a0,quart
	li	$v0,4
	syscall
	li	$a0,100
	div	$t0,$a0
	mfhi	$t0		#change in coins(1-99 cents)
	li	$a0,25
	div	$t0,$a0
	mflo	$a0		#amount of quarters
	li	$v0,1
	syscall
	mfhi	$t0		#leftover coins unable to be represented by a quarter
	la	$a0,dime
	li	$v0,4
	syscall
	li	$a0,10
	div	$t0,$a0
	mflo	$a0		#amount of dimes
	li	$v0,1
	syscall
	mfhi	$t0		#leftover coins unable to be represented by a dime
	la	$a0,nickel
	li	$v0,4
	syscall
	li	$a0,5
	div	$t0,$a0
	mflo	$a0		#amount of nickels
	li	$v0,1
	syscall
	mfhi	$t0		#leftover coins unable to be represented by a nickel
	la	$a0,penny
	li	$v0,4
	syscall
	move	$a0,$t0		#By now, the coins can only be represented via pennies
	li	$v0,1
	syscall
	li	$v0,10		#exit
	syscall