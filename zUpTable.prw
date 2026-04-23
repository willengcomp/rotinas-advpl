#Include "TOTVS.ch"

/*/{Protheus.doc} u_upTbCSV()
Função para ler CSV, atualizar RA_CODUNIC e gerar log de conferência em CSV.
@author Will
@since 20/03/2026
/*/
User Function upTbCSV()
    Local cFilePath := tFileDialog("CSV files (*.csv)", "Seleção de Arquivo CSV",,, .F.,)

    If !Empty(cFilePath)
        ProcSraCSV(cFilePath)
    Else
        FWAlertWarning("Nenhum arquivo selecionado.", "Aviso")
    EndIf
Return

Static Function ProcSraCSV(cFilePath)
    Local oFile      := FwFileReader():New(cFilePath)
    Local oWrite     := Nil
    Local cOutFile   := "\spool\conferencia_SRA_" + DToS(Date()) + "_" + StrTran(Time(), ":", "") + ".csv"
    Local nLinha     := 0
    Local nTotal     := 0
    Local nCount     := 0
    Local aArea      := GetArea()
    Local cLine      := ""
    Local aLine      := {}
    Local aHeader    := {}
    Local nPosCPF    := 0, nPosMat := 0
    Local cCPF       := ""
    Local cMatric    := ""
    Local cCodAnt    := ""
    Local cLog       := "LOG DE PROCESSAMENTO SRA:" + CRLF + Replicate("-", 60) + CRLF

    If !oFile:Open()
        FWAlertError("Não foi possível abrir o arquivo de origem.", "Erro")
        Return
    EndIf

    // Inicializa o arquivo de saída (CSV de conferência)
    oWrite := FWFileWriter():New(cOutFile, .T.)
    If !oWrite:Create()
        FWAlertError("Não foi possível criar o arquivo de saída em: " + cOutFile, "Erro")
        oFile:Close()
        Return
    EndIf

    // Escreve o cabeçalho no arquivo de saída
    oWrite:Write("NOME;CPF;CODUNI_ANTIGO;CODUNI_ATUALIZADO" + CRLF)

    DbSelectArea("SRA")
    SRA->(DbSetOrder(0)) 

    While oFile:HasLine()
        nLinha++
        cLine := oFile:GetLine()

        If Empty(cLine) .Or. AllTrim(cLine) == ";"
            Loop
        EndIf

        // 1. Processa o Cabeçalho do arquivo de ORIGEM
        If nLinha == 1
            aHeader := StrTokArr2(cLine, ";", .T.)
            nPosCPF := AScan(aHeader, {|x| Upper(AllTrim(x)) == "CPF"})
            nPosMat := AScan(aHeader, {|x| Upper(AllTrim(x)) == "Esocial"})

            If nPosCPF == 0 .Or. nPosMat == 0
                FWAlertError("Colunas 'CPF' ou 'MATRICULA' não encontradas.", "Erro de Formato")
                oFile:Close()
                oWrite:Close()
                Return
            EndIf
            Loop
        EndIf

        // 2. Processa os dados
        nTotal++
        aLine   := StrTokArr2(cLine, ";", .T.)
        cCPF    := PadL(AllTrim(aLine[nPosCPF]), 11, "0")
        cMatric := PadL(AllTrim(aLine[nPosMat]), 6, "0")

        // Busca na SRA
        SRA->(DbGoTop())
        LOCATE FOR SRA->RA_CIC == cCPF .And. SRA->RA_SITFOLH != "D"
        
        If Found()
            cCodAnt := SRA->RA_CODUNIC
            
            RecLock("SRA", .F.)
                SRA->RA_CODUNIC := cMatric
            SRA->(MsUnlock())
            
            // Grava no arquivo CSV de conferência: NOME;CPF;ANTIGO;NOVO
            oWrite:Write(AllTrim(SRA->RA_NOME) + ";" + ;
                         cCPF + ";" + ;
                         AllTrim(cCodAnt) + ";" + ;
                         cMatric + CRLF)
            
            nCount++
        Else
            cLog += "Linha " + cValToChar(nLinha) + " | CPF: " + cCPF + " -> NAO ENCONTRADO/DEMITIDO" + CRLF
        EndIf
    EndDo

    oFile:Close()
    oWrite:Close()
    RestArea(aArea)

    // Resumo final
    If nCount < nTotal
        AutoGrLog(cLog)
        MostraErro()
    EndIf

    FWAlertInfo("Processamento concluído!" + CRLF + ;
                "Arquivo de conferência gerado em: " + cOutFile + CRLF + CRLF + ;
                "Total processado: " + cValToChar(nTotal) + CRLF + ;
                "Atualizados: " + cValToChar(nCount), "Sucesso")
Return
