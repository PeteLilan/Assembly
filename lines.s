#
#	Name:	Patel,Neil
#	Project:	3
#	Due:	4/8/24
#	Course:	cs-2640-01-sp24
#
#	Description:
#		A program that implements an array to store input lines of text and then output the array constructed
#
	.data
name:	.asciiz	"Lines by N. Patel\n\n"

prompt:	.asciiz	"Enter lines? "

lines:	.word	addr1, addr2, addr3, addr4, addr5, addr6, addr7, addr8, addr9, addr10

addr1:	.asciiz	""
addr2:	.asciiz	""
addr3:	.asciiz	""
addr4:	.asciiz	""
addr5:	.asciiz	""
addr6:	.asciiz	""
addr7:	.asciiz	""
addr8:	.asciiz	""
addr9:	.asciiz	""
addr10:	.asciiz	""

LINELEN = 40			#accounts for 40 bytes to represent the characters and the zero byte which doesn't get counted in cstrlen

linebuf:	.space	LINELEN

linecnt:	.word	0		#how many lines were entered

MAXLINES = 10			#maximum amount of lines that can be stored
	
	.text

main:	la	$a0,name		#prints N. Patel
	li	$v0,4
	syscall
	la	$a0,'\n'
	la	$t7,lines		#line array
	li	$v0,11
	lw	$t9,linecnt	#counter for iterations of loop
loop:	la	$a0,prompt	#"enter text?" prompt
	li	$v0,4
	syscall
	la	$a0,linebuf
	li	$a1,LINELEN
	li	$v0,8		#store input into the line buffer
	syscall
	lb	$t8,linebuf	#checks what is the first byte of input
	beq	$t8,10,reset	#the ASCII value for \n is 10, if the first byte is an \n char, we get out of loop
	jal	cstrdup		#a procedure that takes a string input and duplicates it
	sw	$v0,($t7)		#string duplicate gets stored into the line array
	addiu	$t7,$t7,4		#offset by 1 index
	addi	$t9,$t9,1		#increment our iteration count
	move	$a0,$v0
	jal	cstrlen		#I do this to see the length of input since that can affect the formatting in the output
	blt	$v0,39,shortstr	#in the event of the user typing in the maximum number of characters (40), then there won't be a \n to go to the next line, this is to compensate for that event
	la	$a0,linebuf
	lb	$t8,38($a0)
	beq	$t8,10,shortstr
	la	$a0,'\n'		#will execute if input is 40 bytes long, excluding the zero byte
	li	$v0,11
	syscall
shortstr:	bge	$t9,MAXLINES,reset	#after 10 iterations, we head to our print section where the code prints out the input
	b	loop
reset:	la	$t7,lines		#starts back at the beginning of the array
	li	$t4,0		#a new counter since the amount of printing won't always be 10 times
	la	$a0,'\n'
	li	$v0,11
	syscall
print:	bge	$t4,$t9,end	#this loop iterates until the $t9th iteration since not all arrays need to print 10 elements
	lw	$a0,($t7)		#take the string in t7 to put into a0
	move	$t3,$a0		#save a0's string value
	jal	cstrlen		#gives us the length of a0's string
	move	$t5,$v0		#saved to later use in case string is 40 bytes long and doesn't end with \n
	move	$a0,$v0		#print the length
	li	$v0,1
	syscall
	la	$a0,':'
	li	$v0,11
	syscall
	move	$a0,$t3		#print the original string from array
	li	$v0,4
	syscall
	blt	$t5,39,tinystr	#in the event that the string doesn't end with \n due to length limitations
	lb	$t8,38($a0)
	beq	$t8,10,tinystr
	la	$a0,'\n'
	li	$v0,11
	syscall
tinystr:	addiu	$t7,$t7,4		#go to next index
	addi	$t4,$t4,1		#increment iteration
	b	print
end:	li	$v0,10		#program is done
	syscall
#int cstrlen(string source)
#returns the length of a source string(stored in v0), does not count the zero byte but the \n is counted
#parameter:a0 is the source string
#regs:t0 and v0
#return:v0 is the length of the source string, excluding the zero byte but can include the \n byte
#regs: t0 is the reg that holds a byte from the source string and v0 is the counter to count the length until we reach the zero byte
cstrlen:	li	$v0,0		#length counter
while:	lb	$t0,($a0)
	beqz	$t0,length	#if t0 is holding a zero byte, we jr ra, v0 does not increment if t0 is holding a zero byte
	addi	$v0,$v0,1
	addiu	$a0,$a0,1
	b	while
length:	jr	$ra
#address malloc(int size)
#allocates a block of size bytes of dynamic memory and returns the address to the beginning of the block, the amount of bytes returned is always a multiple of 4
#parameter:a0 is the amount of bytes being asked to be allocated by the procedure
#regs:a0, v0
#return:v0 points to the free bytes allocated by the procedure
#regs:a0 is the amount of bytes that we want to allocate, we make it a multiple of 4 by adding 3 and clearing out the lower 2 bits via shifting, after that we syscall 9 and that output is already stored into v0 so we jr ra
malloc:	addi	$a0,$a0,3
	srl	$a0,$a0,2
	sll	$a0,$a0,2
	li	$v0,9
	syscall			#v0<----malloc(a0), v0 points to the free bytes
	jr	$ra
#cstring cstrdup(cstring source)
#returns address of the duplicated source string, uses cstrlen and malloc (therefore non-leaf proc)
#parameter:a0 holds the source string we will duplicate
#regs:$sp,$ra,$t3,$t2,$v0
#return:in $v0, we have a duplicate of the source string from a0
#regs:$sp is used to account for this proc being a non-leaf proc, t2 is used to load bytes from a0 and then store bytes to the bytes allocated by malloc in v0, t3 is used to traverse those bytes.
cstrdup:	la	$t1,linebuf
	addi	$sp,$sp,-8
	sw	$ra,($sp)		#push
	jal	cstrlen		#obtain length of string, length returns in v0, we use this to find out how many bytes must be allocated by malloc
	lw	$ra,($sp)		#pop
	addi	$sp,$sp,4
	addi	$a0,$v0,1		#accounts for the 0 byte, v0 came from cstrlen
	sw	$ra,($sp)
	jal	malloc		#returns address in v0, v0 for now is cdst, we use these free bytes to build our duplicate string
	lw	$ra,($sp)
	addi	$sp,$sp,4
	la	$a0,linebuf	#a0 has the source string, v0 has free bytes
	move	$t3,$v0		#t3 also points to the bytes
dup:	lb	$t2,($a0)		#put byte into t2
	sb	$t2,($t3)		#store into t3
	beqz	$t2,dupdone	#until zerobyte
	addiu	$a0,$a0,1
	addiu	$t3,$t3,1
	b	dup
dupdone:	jr	$ra		#done iterating