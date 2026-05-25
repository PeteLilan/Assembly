#
#	Name:	Patel, Neil
#	Project:	4
#	Due:	4/26/24
#	Course:	cs-2640-01-sp24
#	Description:
#		A program that implements a linked list to store element names from the periodic table (from a file). Then it will print the names of the elements in order.
#

	.data
head:	.word	0
input:	.space	80
DATA = 0
NEXT = 4
ptfname:	.asciiz	"C:\Users\patel\Downloads\enames.dat"
name:	.asciiz	"Elements by N. Patel v0.1\n\n"
elements:	.asciiz	" elements\n\n"
	.text
main:
	la	$a0,name		#title
	li	$v0,4
	syscall
	la	$a0,ptfname
	li	$a1,0
	jal	open		#open the file, params are file and mode respectively, a1 = 0 = read only
	addiu	$sp,$sp,-4
	sw	$s0($sp)		#s0 = file descriptor (fd)
	beq	$v0,-1,nofile	#in case there's no file, we branch to the end
	li	$t9,0		#t9 = counts how many elements are in file(also says how much this loop iterates)
	move	$s0,$v0		#the return value from open is in v0 and v0 holds the file descriptor
while:	move	$a0,$s0		#fd
	la	$a1,input		#buffer
	jal	fgetln
	blez	$v0,endw		#if no characters are read on the line, it's empty and we branch out of while
	la	$a0,input
	jal	cstrdup		#duplicate the string
	move	$a0,$v0
	lw	$a1,head
	jal	getnode		#here we set a0 to be the dupplicated string, and a1 as the head(latest node added), this creates a new node with a0 being data and a1 being next
	sw	$v0,head		#the newest node made is now the new head of the linked list
	addi	$t9,$t9,1		#one new element has been added to the list
	b	while
endw:	move	$a0,$s0
	jal	close		#closes file
	move	$a0,$t9
	li	$v0,1
	syscall			#print the number of elements(t9)
	la	$a0,elements
	li	$v0,4
	syscall
	lw	$a0,head
	la	$a1,print
	jal	traverse		#now we traverse, traverse is recursive and will print the end(node pointing to 0) of the linked list first

nofile:	lw	$s0,($sp)
	addiu	$sp,$sp,4
	li	$v0,10
	syscall			#end

# address node getnode (address data,address next) - returns an address to a new node initialized with data and next, the new node becomes the new head, calls malloc
# parameters
# 	a0: data
#	a1: next
# return:
#	v0: new node with data and a next pointer
#
getnode:
	addiu	$sp,$sp,-4
	sw	$ra,($sp)
	move	$t2,$a0		#preserve a0's original value
	li	$a0,8
	jal	malloc		#allocate 8 bytes for the node
	move	$a0,$t2		#restore a0
	sw	$a0,DATA($v0)	#first 4 bytes are for the data(element name)
	sw	$a1,NEXT($v0)	#last 4 bytes are for the pointer to the next node
	lw	$ra,($sp)
	addiu	$sp,$sp,4
	jr	$ra		#return

# void print (cstring source) - output source to the console using format: #:$ where $ is the string and # is the length of the string, calls cstrlen
# parameters
# 	a0: source
# return:
#	v0: prints the data of the node
#
print:
	addiu	$sp,$sp,-4
	sw	$ra,($sp)
	move	$t3,$a0		#save the node value of a0
	lw	$a0,DATA($a0)
	move	$t4,$a0		#save the value of a0
	jal	cstrlen
	move	$a0,$v0
	li	$v0,1
	syscall			#print the length
	la	$a0,':'
	li	$v0,11
	syscall			#print : character
	move	$a0,$t4
	li	$v0,4
	syscall			#print the data
	move	$a0,$t3
	lw	$ra,($sp)
	addiu	$sp,$sp,4
	jr	$ra		#return

# void traverse (address list, address proc) - traverses list and calls proc(print) by passing the data of the node visit. Uses recursion to go from the latest node added to the first one added
# parameters
# 	a0: list
#	a1: proc
# return:
#	v0: new node with data and a next pointer
#
traverse:
	addiu	$sp,$sp,-8
	sw	$a0,4($sp)
	sw	$ra,($sp)
	beqz	$a0,endt		#once a0 hits the zero pointer, we have reached our base case and begin returning
	lw	$a0,NEXT($a0)	#a0 is now the next pointer of node
	jal	traverse		#the recursion
	lw	$a0,4($sp)
	jalr	$a1		#going to go print
endt:	lw	$ra,($sp)
	lw	$a0,4($sp)
	addiu	$sp,$sp,8
	jr	$ra		#return

# int length = cstrlen (cstring source) - returns the length of cstring source(zero byte not counted)
# parameters
# 	a0:cstring source
# return:
#	v0: length of source as an int(counts every character before the zero byte)
#
cstrlen:	li	$v0,0		#length counter
while2:	lb	$t0,($a0)
	beqz	$t0,length	#if t0 is holding a zero byte, we jr ra, v0 does not increment if t0 is holding a zero byte
	addi	$v0,$v0,1
	addiu	$a0,$a0,1
	b	while2
length:	jr	$ra
# address addr = malloc (int size) - allocates a block of size bytes of dynamic memory and returns the address to the beginning of the block using syscall 9
# parameters
# 	a0: int size
# return:
#	v0: address of the beginning of the block of consecutive bytes
#
malloc:	addi	$a0,$a0,3
	srl	$a0,$a0,2
	sll	$a0,$a0,2
	li	$v0,9
	syscall			#v0<----malloc(a0), v0 points to the free bytes
	jr	$ra
# cstring dup = cstrdup (cstring source) - returns the address of the duplicated source, calls cstrlen and malloc
# parameters
# 	a0: cstring source
# return:
#	v0: the address of the duplicated source
#
cstrdup:	la	$t1,input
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
	la	$a0,input		#a0 has the source string, v0 has free bytes
	move	$t3,$v0		#t3 also points to the bytes
dup:	lb	$t2,($a0)		#put byte into t2
	sb	$t2,($t3)		#store into t3
	beqz	$t2,dupdone	#until zerobyte
	addiu	$a0,$a0,1
	addiu	$t3,$t3,1
	b	dup
dupdone:	jr	$ra		#done iterating