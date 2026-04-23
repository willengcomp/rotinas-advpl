#Include "TOTVS.ch"
#Include "RWMAKE.ch"

/*/{Protheus.doc} zGV194
    Cálculo de média de verba 012 para férias
    @type  Function
    @author Wilkerson
    @since 16/03/2026
/*/
User Function zGV194()
    Local cPD       := "012" // Código da verba a ser calculada
    Local cV022     := "022" // Código da verba para somar prem fund man
    Local cV116     := "116" // Código da verba para somar dif prem rem varia
    Local cV152     := "152" // Código da verba para somar prem prod mes anterior
    Local cV192     := "192" // Código da verba para somar prem mes anterior
    Local cV193     := "193" // Código da verba para somar prem retirada mes anterior
    Local nTotal    := 0
    Local nValor    := 0
    Local nMeses    := 12
    Local status    := upper(SRF->RF_STATUS)
    Local dIniPer   := SRF->RF_DATABAS
    Local dFimPer   := SRF->RF_DATAFIM


    if status != "A" 
        // Busca o somatório dos valores (RD_VALOR) na SRD
        nV022 := BuscaPD(cV022, "V", dIniPer, dFimPer)
        nV116 := BuscaPD(cV116, "V", dIniPer, dFimPer)
        nV152 := BuscaPD(cV152, "V", dIniPer, dFimPer)
        nV192 := BuscaPD(cV192, "V", dIniPer, dFimPer)
        nV193 := BuscaPD(cV193, "V", dIniPer, dFimPer)
        nV012 := BuscaPD(cPD  , "V", dIniPer, dFimPer)
        //nTotal := BuscaPD(cPD, "V", dIniPer, dFimPer)
        nTotal :=  nV022 + nV116 + nV152 + nV192 + nV193 + nV012
        nValor := nTotal / nMeses // Divide o total por 12 meses para obter a média mensal
        nValor := Round(nValor, 2)
    else
        FWAlertWarning("Status do registro é diferente de 'A'. Cálculo não será realizado.", "Aviso")
    EndIf

Return nValor

/*/{Protheus.doc} fBuscaPD
    Executa a query na SRD (Folha Fechada)
    @param cPD, Character, Código da Verba
    @param cTipo, Character, "V" para Valor,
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
