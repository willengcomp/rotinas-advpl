#Include "TOTVS.ch"
#Include "RWMAKE.ch"

/*/{Protheus.doc} zGV198
    Cálculo de média de verba para 2ª parcela do 13º (Roteiro 132)
    Busca o total das médias e subtrai o que já foi pago na 1ª parcela (SRD)
    @author Wilkerson
    @since 17/04/2026
/*/
User Function zGV198()
    Local cPD       := "012" 
    Local cV022     := "022" 
    Local cV116     := "116" 
    Local cV152     := "152" 
    Local cV192     := "192" 
    Local cV193     := "193" 
    Local cV195     := "195" // Verba da 1ª Parcela já paga
    Local cV385     := "385" // teste
    
    Local nTotal    := 0
    Local nMédiaTot := 0
    Local nValor1P  := 0
    Local nValor2P  := 0
    Local nMeses    := 11 // Divisor padrão do FOLHA 10 para 13º
    
    Local nAno      := RCH->RCH_ANO
    Local dIniPer   := CTOD("01/01/" + cValToChar(nAno))
    Local dFimPer   := RCH->RCH_DTFIM 

    // 1. Busca o somatório de todas as verbas de média no ano
    nV022 := BuscaPD(cV022, "V", dIniPer, dFimPer)
    nV116 := BuscaPD(cV116, "V", dIniPer, dFimPer)
    nV152 := BuscaPD(cV152, "V", dIniPer, dFimPer)
    nV192 := BuscaPD(cV192, "V", dIniPer, dFimPer)
    nV193 := BuscaPD(cV193, "V", dIniPer, dFimPer)
    nV012 := BuscaPD(cPD  , "V", dIniPer, dFimPer)
    nV385 := BuscaPD(cV385, "V", dIniPer, dFimPer)
    
    nTotal := nV022 + nV116 + nV152 + nV192 + nV193 + nV012

    If nTotal > 0
        // 2. Calcula a Média Integral (100%)
        nMédiaTot := nTotal / nMeses
        nMédiaTot := Round(nMédiaTot, 2)

        // 3. BUSCA NA SRD QUANTO FOI PAGO NA 1ª PARCELA
        // Usamos a sua função BuscaPD para ler o histórico real (Verba 195)
        nValor1P := BuscaPD(cV195, "V", dIniPer, dFimPer)

        // 4. A 2ª Parcela é a diferença
        // Usamos Max(..., 0) para evitar que o valor fique negativo por erro de histórico
        nValor2P := Max(nMédiaTot - nValor1P, 0)
    EndIf

Return nValor2P

/*/{Protheus.doc} fBuscaPD
    Executa a query na SRD (Folha Fechada)
/*/
Static Function BuscaPD(cPD, cTipo, dIniPer, dFimPer)
    Local nRet       := 0
    Local cAliasSRD  := GetNextAlias()
    Local cMat       := SRA->RA_MAT

    BeginSQL Alias cAliasSRD
        SELECT 
            SUM(RD_VALOR) AS VALOR_TOTAL
        FROM 
            %Table:SRD% SRD
        WHERE 
            SRD.RD_MAT   = %Exp:cMat% AND
            SRD.RD_PD    = %Exp:cPD% AND
            SRD.RD_DTREF BETWEEN %Exp:DTOS(dIniPer)% AND %Exp:DTOS(dFimPer)% AND
            SRD.%NotDel%
    EndSQL

    If (cAliasSRD)->(!EOF())
        nRet := (cAliasSRD)->VALOR_TOTAL
    EndIf

    (cAliasSRD)->(DBCloseArea())

Return nRet
