#Include "TOTVS.ch"
#Include "RWMAKE.ch"

/*/{Protheus.doc} zGV195
    Cálculo de média de verba 012 para décimo terceiro salário
    @type  Function
    @author Wilkerson
    @since 16/03/2026
/*/
User Function zGV195()
    Local cPD       := "012" // Código da verba a ser calculada
    Local cV022     := "022" // Código da verba para somar prem fund man
    Local cV116     := "116" // Código da verba para somar dif prem rem varia
    Local cV152     := "152" // Código da verba para somar prem prod mes anterior
    Local cV192     := "192" // Código da verba para somar prem mes anterior
    Local cV193     := "193" // Código da verba para somar prem retirada mes anterior
    Local nTotal    := 0
    Local nValor    := 0
    Local nMeses    := 11
    Local dIniPer   := RCH->RCH_DTINI // Data de referência para o cálculo, pode ser a data atual ou a data de início das férias
    Local dFimPer   := RCH->RCH_DTFIM // Data final para o cálculo, pode ser a data atual ou a data de fim das férias   
    Local nAno      := RCH->RCH_ANO // ano atual para o cálculo
    Local nPorcent  := NPERCENTUA // Porcentagem para cálculo do 13º, se aplicável
    //Local cRot      := CROTEIRO // Roteiro do cálculo, para verificar se é rescisão ou férias/abono
    //Local cTipoRes  := ""
    
    /*if cRot == "RES"
        //1. Testa qual é o tipo de rescisão
        cTipoRes := RG_TIPORES

        if cTipoRes == "01"
            // Busca o somatório dos valores (RD_VALOR) acumulados na SRD
            nTotal := BuscaPD(cPD,"V",dIniPer, dFimPer)
            
            If nTotal > 0
                nValor := nTotal / nMeses       // Média mensal
                // Arredonda para o padrão de moeda
                nValor := Round(nValor, 2)
            EndIf      
        EndIf
        Return nValor        
    EndIf*/

    dIniPer := CTOD("01/01/" + cValToChar(nAno)) // Considera o início do ano como data inicial para o cálculo

            // Busca o somatório dos valores (RD_VALOR) na SRD
        nV022 := BuscaPD(cV022, "V", dIniPer, dFimPer)
        nV116 := BuscaPD(cV116, "V", dIniPer, dFimPer)
        nV152 := BuscaPD(cV152, "V", dIniPer, dFimPer)
        nV192 := BuscaPD(cV192, "V", dIniPer, dFimPer)
        nV193 := BuscaPD(cV193, "V", dIniPer, dFimPer)
        nV012 := BuscaPD(cPD  , "V", dIniPer, dFimPer)
        
        //nTotal    := BuscaPD(cPD,"V",dIniPer, dFimPer)
        nTotal :=  nV022 + nV116 + nV152 + nV192 + nV193 + nV012
        If nTotal > 0
            nValor := nTotal / nMeses // Divide o total por 12 meses para obter a média mensal
            nValor := nValor * nPorcent // Aplica a porcentagem para o cálculo do 13º, se aplicável
            nValor := Round(nValor, 2) // Arredonda para o padrão de moeda
        endIf
Return nValor

/*/{Protheus.doc} fBuscaPD
    Executa a query na SRD (Folha Fechada)
    @param cPD, Character, Código da Verba
    @param cTipo, Character, "V" para Valor
    @param dIniPer, Date, Data inicial do período
    @param dFimPer, Date, Data final do período
/*/
Static Function BuscaPD(cPD, cTipo, dIniPer, dFimPer)
    Local nRet      := 0
    Local cAliasSRD := GetNextAlias()
    Local cMat      := SRA->RA_MAT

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
        nRet    := (cAliasSRD)->VALOR_TOTAL
    EndIf

    (cAliasSRD)->(DBCloseArea())

Return nRet

