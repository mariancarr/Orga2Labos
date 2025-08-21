
global Pintar_asm

;void Pintar_asm(unsigned char *src,
;              unsigned char *dst,
;              int width,
;              int height,
;              int src_row_size,
;              int dst_row_size);



Pintar_asm:
	push rbp
	mov rbp, rsp
	push r10
	push r11
	;si se rompe hacer un realloc

	mov r10, rdx	;width
	mov r11, rcx	;height
	mov al, -1

	pxor xmm7, xmm7 ;negro
next:
	cmp rcx, r11
	je fullN
	mov r8, r11
	dec r8
	cmp rcx, r8
	je fullN
	cmp rcx, 2
	je fullN
	cmp rcx, 1
	je fullN
	cmp rdx, 4
	je derN
	cmp rdx, r10
	je izqN
	pcmpeqd xmm0, xmm0
	jmp guardar
fullN:
	pxor xmm0, xmm0
	jmp guardar
derN:
	pcmpeqd xmm0, xmm0
	pblendw xmm0, xmm7, 11110000b
	jmp guardar
izqN:
	pcmpeqd xmm0, xmm0
	pblendw xmm0, xmm7, 00001111b
	jmp guardar
guardar:
	pinsrb xmm0, al, 00001111b
	pinsrb xmm0, al, 00001011b
	pinsrb xmm0, al, 00000111b
	pinsrb xmm0, al, 00000011b
	movdqu [rsi], xmm0
	add rsi, 16
	sub rdx, 4
	jnz next
	mov rdx, r10
	dec rcx
	jnz next

	pop r11
	pop r10
	pop rbp
	ret
	


