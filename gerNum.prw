#Include "TOTVS.ch"
#Include "RWMAKE.ch"

/*/{Protheus.doc} zGV195
    Cálculo do nosso número para gerar o CNAB do banco bradesco
    @type  Function
    @author Wilkerson
    @since 16/04/2026
/*/


User Function GerNosso()
    Local cRet      := ""
    Local cNum      := "" // Nosso número (deve ter 11 dígitos)
    Local cCODCat   := "09" // Código da carteira
    Local cDV       := "" // Dígito verificador
    
    // 1. Obtém o Nosso Número garantindo que tenha 11 dígitos
    // Se a função NOSSONUM() retornar algo maior, pegamos apenas os 11
    cNum := RIGHT(ALLTRIM(NOSSONUM()), 11)
    //2. Monta a base para cálculo do DV: Código da carteira + Nosso Número
    // Pesos 2 a 7, Módulo 11
    cDV := Mod11(cCODCat + cNum, 7)
    
    // 3. Monta o Nosso Número (11) + DV (1)
    // No layout do arquivo (Posições 071 a 082), o campo totaliza 12 posições 
    cRet := cNum + cDV 
    
Return cRet

/*
* Função Modulo 11 para gerar Digito Verificador do Bradesco
* Autor Rai Siqueira, Raphael Mendes
*/

Static Function Mod11(cData,nPeso)

Local L, D, P := 0

L := Len(cdata)
D := 0
P := 1

While L > 0
    P := P + 1
    D := D + (Val(SubStr(cData, L, 1)) * P)
    
    If P = nPeso
        P := 1
    EndIf
 
 L := L - 1

EndDo
  
D := 11 - (mod(D,11))


IF D == 11 //Se o resto for 11, o digito verificador será 0
    D := 0
Endif

IF D == 10 //Se o resto for 10, o dígito verificador será P
    D := "P"
Endif
 
D := cValtoChar(D)

Return(D)
