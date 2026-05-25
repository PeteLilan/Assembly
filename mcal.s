#
#	Name:	Patel,Neil
#	Project:	2
#	Due:	3/18/24
#	Course:	cs-2640-01-sp24
#
#	Description:
#		A program that takes in a month and year and outputs a corresponding mini monthly calendar 
#
	.data
prompt:	.asciiz	"Mini Calendar by N. Patel\n\nEnter the month? "

prompt2:	.asciiz	"Enter the year? "

days:	.word	31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31

weekdays:	.asciiz	"\nSun Mon Tue Wed Thu Fri Sat\n"

singlespace:
	.asciiz	" "

doublespace:
	.asciiz	"  "

triplespace:
	.asciiz	"   "

biggestspace:
	.asciiz	"    "

months:	.word	January, February, March, April, May, June, July, August, September, October, November, December

January:	.asciiz	"January "

February:	.asciiz	"February "

March:	.asciiz	"March "

April:	.asciiz	"April "

May:	.asciiz	"May "

June:	.asciiz	"June "

July:	.asciiz	"July "

August:	.asciiz	"August "

September:
	.asciiz	"September "

October:	.asciiz	"October "

November:	.asciiz	"November "

December:	.asciiz	"December "

	.text
main:
	la	$a0,prompt
	li	$v0,4
	syscall
	li	$v0,5
	syscall
	move	$t0,$v0		#t0 = month
	la	$a0,prompt2
	li	$v0,4
	syscall
	li	$v0,5
	syscall
	move	$t1,$v0		#t1 = year
	li	$t4,14		#temporary value
	sub	$t2,$t4,$t0
	div	$t2,$t2,12	#t2 = a, a = (14 - month)/12
	sub	$t3,$t1,$t2	#t3 = y, y = year - a
	mul	$t2,$t2,12	#a's original value is no longer needed
	add	$t4,$t0,$t2
	sub	$t4,2		#t4 = m, m= month + 12a - 2
	
	addi	$t5,$t3,1		#calculate d
	srl	$t2,$t3,2		#t2 will hold the quotients of terms present in the day of the week equation for now
	add	$t5,$t5,$t2
	div	$t2,$t3,100
	sub	$t5,$t5,$t2
	div	$t2,$t3,400
	add	$t5,$t5,$t2
	mul	$t2,$t4,31
	div	$t2,$t2,12
	add	$t5,$t5,$t2
	rem	$t5,$t5,7		#t5 = d, d = (day + y +y/4 - y/100 + y/400 + 31 * m / 12) % 7
	la	$t2,days
	la	$t3,months
	sub	$t6,$t0,1		#to account for the the array of days being 0 based
	sll	$t6,$t6,2		#each index is spaced 4 bytes apart, bytes in arrays are consecutive
	addu	$t2,$t2,$t6
	addu	$t3,$t3,$t6
	lw	$t6,($t2)		#t6 has the days in the relevant month
	lw	$t7,($t3)		#t7 correlates the numerical month input to the month's name
	li	$a0,'\n'
	li	$v0,11
	syscall
	move	$a0,$t7		#print month's name
	li	$v0,4
	syscall
	move	$a0,$t1
	li	$v0,1		#print the year
	syscall
	la	$a0,weekdays	#print the week day header
	li	$v0,4
	syscall
	li	$t4,0

leapyear:	bne	$t0,2,spaces	#go to spaces if month is NOT February
	andi	$t7,$t1,3		#getting the remainder of the year over 4
	bnez	$t7,divby400	#checks if year wasn't completely divisible by 4, if this isn't divisible by 4 then we check if it's divisible by 400 since there's an or relationship
	rem	$t7,$t1,100
	beqz	$t7,divby400	#checks to see if divisible by 100
	li	$t6,29
	b	spaces
divby400:	rem	$t7,$t1,400
	bnez	$t7,spaces	#go to spaces if year is not divisible by 400
	li	$t6,29

spaces:	beq	$t4,$t5,endif	#go to endif if t4(an incrementor) matches t5(day of the week). This loop is meant to start the 1st day on the right weekday.
	la	$a0,biggestspace
	li	$v0,4
	syscall
	addi	$t4,$t4,1
	b	spaces

endif:	la	$a0,doublespace	#starts day 1 off by having it preceded with 2 spaces
	li	$v0,4
	syscall
	li	$a0,1		#day 1 gets printed
	li	$v0,1
	syscall
	addi	$t5,$t5,1		#adjusting d's value since day has been printed
	rem	$t5,$t5,7

while:	beq	$a0,$t6,end	#exits loop when a0 the incrementer equals how many days are in the month
	addi	$a0,$a0,1		#a0 incremented to prepare the next day print
	bnez	$t5,numberspaces	#branches if we're not on a day with a d value of 0 to account for the lack of a new line
	move	$t3,$a0		#t3 takes a0's value while a0 is used for printing
	la	$a0,'\n'
	li	$v0,11
	syscall
	bgt	$t3,9,twodigit	#branches if the number has 2 digits, this section is for accounting a change in the size of spaces
	la	$a0,doublespace	#this will only get executed if the number is single digit and starts a new line
	li	$v0,4
	syscall
	move	$a0,$t3		#a0 value restored
	b	numbers		#goes to where single digit numbers are printed
twodigit:	la	$a0,singlespace	#execute following code if t3 holds a double digit number and is on a new line
	li	$v0,4
	syscall
	move	$a0,$t3		#a0 value restored
	b	numbers
numberspaces:
	move	$t3,$a0		#a0 value stored in t3 so a0 can print spaces, this section is for the spaces between single digit numbers and that are on the same line
	bgt	$t3,9,twospace	#branches if number has 2 digits
	la	$a0,triplespace
	li	$v0,4
	syscall
	move	$a0,$t3		#a0 value restored
	b	numbers
twospace:	la	$a0,doublespace	#for double digit numbers not on a new line
	li	$v0,4
	syscall
	move	$a0,$t3		#a0 value restored
numbers:	li	$v0,1		#where the day's number gets printed, each label in this loop eventually branched to numbers
	syscall
	addi	$t5,$t5,1
	rem	$t5,$t5,7		#d value updated
	b	while		#loop back

end:	li	$a0,'\n'
	li	$v0,11
	syscall
	li	$v0,10
	syscall