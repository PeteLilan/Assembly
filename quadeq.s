#
#	Name:	Patel, Neil
#	Project:	5
#	Due:	5/10/24
#	Course:	cs-2640-01-sp24
#	Description:
#		A program that prompts the user for coefficients a,b, and c of a quadratic equation (ax^2+bx+c = 0) and outputs the solutions using double precision floating point
#
	.data
name:	.asciiz	"Quadratic Equation Solver v0.1 by N. Patel\n\n"
prompt1:	.asciiz	"Enter value for a? "
prompt2:	.asciiz	"Enter value for b? "
prompt3:	.asciiz	"Enter value for c? "
a:	.double	0.0
b_var:	.double	0.0
c:	.double	0.0
notquad:	.asciiz	"Not a quadratic equation."
linear_x:	.asciiz	"x = "
x1:	.asciiz	"x1 = "
x2:	.asciiz	"x2 = "
imag_msg:	.asciiz	"Roots are imaginary."

	.text
main:
	la	$a0,name
	li	$v0,4
	syscall
	la	$a0,prompt1
	li	$v0,4
	syscall
	li	$v0,7		#a = input, stored in f0:f1
	syscall
	mov.d	$f4,$f0		#f4:f5 = f0:f1, a = f4:f5
	s.d	$f4,a
	la	$a0,prompt2
	li	$v0,4
	syscall
	li	$v0,7		#b = f0:f1
	syscall
	mov.d	$f6,$f0		#f6:f7 = b
	s.d	$f6,b_var
	la	$a0,prompt3
	li	$v0,4
	syscall
	li	$v0,7		#c = f0:f1
	syscall
	mov.d	$f8,$f0		#f8:f9 = c
	s.d	$f8,c
	la	$a0,'\n'
	li	$v0,11
	syscall
	li.d	$f10,0.0
	c.eq.d	$f4,$f10		#does a (f4:f5) equal zero (f10:f11)?
	bc1t	checkB		#if a (f4:f5) does equal zero, we branch to checkB where we check if b is also equal to zero
	mul.d	$f10,$f6,$f6	#if we're here, a is NOT equal to zero, so now we find the discriminant, b^2 -4ac, f10:f11 = b^2 (f6:f7 times itself)
	mul.d	$f16,$f4,$f8	#f16:f17 = a * c (f4:f5 times f8:f9)
	li.d	$f18,4.0
	mul.d	$f16,$f16,$f18	#f16:f17 = f16:f17 * f18:f19 (4.0), which makes f16:f17 equal to 4*ac
	sub.d	$f18,$f10,$f16	#this is where we get the discriminant (d), storing it into f18:f19, by now f10:f11 = b^2 and f16:f17 is equal to 4ac, so we simply equal f18:f19 to whatever b^2 - 4ac is
	li.d	$f10,0.0
	c.lt.d	$f18,$f10		#is d (f18:f19) less than zero (f10:f11)?
	bc1t	imag_num		#if d is less than zero, our roots will be imaginary numbers, therefore if f18:f19 is less than zero, we branch to imag_num
	sqrt.d	$f12,$f18		#if we're still here, the roots are real, let's find them. First we take the square root of d
	mov.d	$f10,$f12		#save sqrt(b^2 -4ac) into f10:f11
	li.d	$f16,-1.0
	mul.d	$f18,$f6,$f16	#f18:f19 = -b, which was by b(f6:f7) * -1.0(f16:f17)
	add.d	$f12,$f18,$f12	#f12:f13 = -b (f18:f19) + sqrt(b^2 - 4ac) (f12:f13)
	li.d	$f16,2.0
	mul.d	$f16,$f4,$f16	#f16:17 = 2.0(f16:f17) * a (f4:f5), this is our 2a
	div.d	$f12,$f12,$f16	#finally I divide f12:f13 (-b + sqrt(b^2 - 4ac)) by f16:f17(2a), this gives f12:f13 the first root of the equation
	la	$a0,x1
	li	$v0,4
	syscall
	li	$v0,3
	syscall			#first root has been printed
	la	$a0,'\n'
	li	$v0,11
	syscall
	mov.d	$f12,$f10		#f12:f13 now has the value of sqrt(d) again, this is why we saved it in f10:f11
	sub.d	$f12,$f18,$f12	#f12:f13 now equals -b (f18:f19) minus sqrt(b^2-4ac)
	div.d	$f12,$f12,$f16	#f12:f13 is now divided by 2a (f16:f17)
	la	$a0,x2
	li	$v0,4
	syscall
	li	$v0,3		#2nd root printed
	syscall
	b	end		#branch to the end of the program

checkB:	c.eq.d	$f6,$f10		#we're here if a = 0, now we ask if b (f6:f7) also equals 0(f10:f11)
	bc1f	linear		#if b doesn't equal zero, we branch to linear, where the equation is treated as a linear equation
	la	$a0,notquad	#we're here if both a and b are equal to 0, this means that the equation is NOT quadratic
	li	$v0,4
	syscall			#we print that the equation is NOT quadratic
	b	end		#branch to the end of the program

imag_num:	la	$a0,imag_msg	#we're here if the discriminant was less than 0, this means that the roots are imaginary
	li	$v0,4
	syscall			#we print that the roots are imaginary
	b	end		#go to the end of the program

linear:	li.d	$f16,-1.0		#this block of code will execute if a = 0, but b does NOT equal zero, therefore the equation is linear
	mul.d	$f16,$f8,$f16	#f16:f17 now equals -c, which was made by multiplying c (f8:f9) with -1.0(f16:f17)
	div.d	$f12,$f16,$f6	#now we divide -c(f16:f17) by b(f6:f7) and store that value into f12:f13
	la	$a0,linear_x
	li	$v0,4
	syscall
	li	$v0,3		#root has been printed
	syscall			#no need to branch to the end of the program, since the end is right below

end:	la	$a0,'\n'		#if we're here, then the program will end
	li	$v0,11
	syscall
	li	$v0,10
	syscall			#end