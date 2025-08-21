global temperature_asm

section .rodata
coso128: dd 128, 128, 128, 128
coso32: dd 32, 32, 32, 32
coso96: dd 96, 96, 96, 96
coso160: dd 160, 160, 160, 160
coso224: dd 224, 224, 224, 224
coso255: dd 255, 255, 255, 255

section .text
;void temperature_asm(unsigned char *src,
;              unsigned char *dst,
;              int width,
;              int height,
;              int src_row_size,
;              int dst_row_size);

;LOS COLORES BIENEN EN ARGB (A en 0 y B en 3)
temperature_asm:
    push rbp
    mov rbp, rsp
    push r15
    push rbx
    sub rsp, 8

    movdqu xmm8, [coso32]
    movdqu xmm9, [coso96]
    movdqu xmm10, [coso128]
    movdqu xmm11, [coso160]
    movdqu xmm12, [coso224]
    movdqu xmm13, [coso255]

    xor r15, r15
    xor rbx, rbx

    mov rax, 3
    movq xmm7, rax
    pshufd xmm7, xmm7, 00000000b
    cvtdq2ps xmm7, xmm7

    .ciclo:
    cmp rbx, rcx
    je .fin
    cmp r15, rdx
    je .sig_fila
    pmovzxbw xmm0, [rdi]
    pcmpeqw xmm6, xmm6
    psrlq xmm6, 16
    pand xmm0, xmm6
    phaddw xmm0, xmm0
    phaddw xmm0, xmm0
    punpckhwd xmm0, xmm0 ;me los copia que es molesto
    psrld xmm0, 16

    cvtdq2ps xmm0, xmm0
    divps xmm0, xmm7
    cvttps2dq xmm0, xmm0
    
    pxor xmm1, xmm1
    movdqa xmm1, xmm0
    pslld xmm1, 2
    paddd xmm1, xmm10       ;en xmm1 quedan los resultados para < 32
    movdqu xmm2, xmm8
    movdqu xmm3, xmm8
    pcmpgtd xmm2, xmm0
    pcmpeqd xmm3, xmm0
    por xmm2, xmm3          ;en xmm2 queda la mascara (al reves) para los resultados
    movdqa xmm6, xmm2       ;xmm6 mascara de usados
    pcmpeqw xmm4, xmm4
    pxor xmm2, xmm4         ;invertimos la mascara
    pand xmm1, xmm2         ;borramos los que no cumplen la guarda
    movdqa xmm5, xmm1       ;xmm5 resultado

    ;pcmpeqd xmm1, xmm1
    pxor xmm1, xmm1
    paddd xmm1, xmm0
    psubd xmm1, xmm8
    pslld xmm1, 2           ;mult 4
    pslld xmm1, 8           
    paddd xmm1, xmm13
    movdqu xmm2, xmm9
    movdqu xmm3, xmm9
    pcmpgtd xmm2, xmm0
    pcmpeqd xmm3, xmm0
    por xmm2, xmm3          ;mascara invertida
    por xmm6, xmm2          ;xmm6 mascara de usados
    pcmpeqw xmm4, xmm4
    pxor xmm2, xmm4         ;mascara bien
    pand xmm1, xmm2         ;limpiar resultados
    pand xmm1, xmm6         ;limpiar resultados con previos
    paddd xmm5, xmm1        ;agregamos resultados

    pxor xmm1, xmm1
    movdqa xmm2, xmm0
    psubd xmm2, xmm9
    pslld xmm2, 2
    paddd xmm1, xmm2
    pslld xmm1, 8
    paddd xmm1, xmm13
    pslld xmm1, 8
    paddd xmm1, xmm13
    psubd xmm1, xmm12       ;resultado
    movdqu xmm2, xmm11
    movdqu xmm3, xmm11
    pcmpgtd xmm2, xmm0
    pcmpeqd xmm3, xmm0
    por xmm2, xmm3          ;mascara invertida
    por xmm6, xmm2          ;xmm6 mascara de usados
    pcmpeqw xmm4, xmm4
    pxor xmm2, xmm4         ;mascara bien
    pand xmm1, xmm2         ;limpiar resultados
    pand xmm1, xmm6         ;limpiar resultados con previos
    paddd xmm5, xmm1        ;agregamos resultados

    pxor xmm1, xmm1
    paddd xmm1, xmm13
    movdqa xmm2, xmm0
    psubd xmm2, xmm11
    pslld xmm2, 2
    psubd xmm1, xmm2
    pslld xmm1, 8
    paddd xmm1, xmm13       ;resultado
    movdqu xmm2, xmm12
    movdqu xmm3, xmm12
    pcmpgtd xmm2, xmm0
    pcmpeqd xmm3, xmm0
    por xmm2, xmm3          ;mascara invertida
    por xmm6, xmm2          ;xmm6 mascara de usados
    pcmpeqw xmm4, xmm4
    pxor xmm2, xmm4         ;mascara bien
    pand xmm1, xmm2         ;limpiar resultados
    pand xmm1, xmm6         ;limpiar resultados con previos
    paddd xmm5, xmm1        ;agregamos resultados

    pxor xmm1, xmm1
    paddd xmm1, xmm13
    movdqa xmm2, xmm0
    psubd xmm2, xmm12
    pslld xmm2, 2
    psubd xmm1, xmm2        ;resultado
    pxor xmm2, xmm2         ;mascara invertida
    por xmm6, xmm2          ;xmm6 mascara de usados
    pcmpeqw xmm4, xmm4
    pxor xmm2, xmm4         ;mascara bien
    pand xmm1, xmm2         ;limpiar resultados
    pand xmm1, xmm6         ;limpiar resultados con previos
    paddd xmm5, xmm1        ;agregamos resultados

	pcmpeqd xmm6, xmm6
	pslld xmm6, 24
    por xmm5, xmm6
    

    .sig_pixeles:
    movq [rsi], xmm5
    add r15, 2
    add rdi, 8
    add rsi, 8
    jmp .ciclo

    .sig_fila:
    xor r15, r15
    inc rbx
    jmp .ciclo

    .fin:
    add rsp, 8
    pop rbx
    pop r15
    pop rbp
    ret

; b = -6 -5 -4 -4
; g = -106 -105 -104 -104
; r = 1 2 3 3
; 0xdd000000dd000000dc000000db000000
; 0xff0398fcff0398fcff0297fbff0196fa
; 197 197 194 191
; 87 87 86 85