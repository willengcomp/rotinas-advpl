#Include "TOTVS.ch"
#Include "RWMAKE.ch"

/*/{Protheus.doc} readCSVFile
(long_description) Função genérica para ler arquivo CSV, validar colunas e exibir em grid
@type user function
@author Will
@since 22/01/2026
@version 2.0
@history 29/01/2026, Refatoração para maior flexibilidade
/*/
User Function readCSVFile()
    Local aArea     := GetArea()
    Local cOrigFile := ""
    Local oFile
    Local aCSVData  := {}
    Local aHeader   := {}
    Local cLine
    Local nLinha    := 0
    Local nCodMov   := 0
    Local aNum      := {}
    Local cAlias    := "SE2"
    Local lBaixado  := .F.
    local n

    // Seleciona o arquivo CSV
    cOrigFile := tFileDialog("CSV files (*.csv)", "Seleção de Arquivos",,,.F.)

    If Empty(cOrigFile)
        MsgStop("Arquivo não selecionado.", "Aviso")
        Return
    EndIf

    // Lê o conteúdo do arquivo CSV
    oFile := FwFileReader():New(cOrigFile)

    If ! oFile:Open()
        MsgStop("Não foi possível abrir o arquivo.", "Erro")
        Return
    EndIf

    While oFile:HasLine()
        ++nLinha
        cLine := oFile:GetLine()

        If nLinha == 1
            // Cabeçalho
            aHeader := StrTokArr2(cLine, ";", .T.)
            nCodMov := aScan(aHeader, {|c| Upper(c) == "CODIGOMOVIMENTO"})
            If nCodMov == 0
                fwAlertInfo("O arquivo não contém a coluna 'CodigoMovimento'.", "Erro de Formato")
                oFile:Close()
                Return
            EndIf
        Else
            // Dados
            AAdd(aCSVData, StrTokArr2(cLine, ";", .T.))
        EndIf
    EndDo
    oFile:Close()

    // Extrai os números da coluna CodigoMovimento
    aEval(aCSVData, {|linha| AAdd(aNum, linha[nCodMov])})

    // Consulta SE2 para verificar baixados
    DbSelectArea(cAlias)
    DbSetOrder(1)

    For n := 1 to len(aNum)
        If SE2->(DbSeek(xFilial("SE2") + cNum))
            lBaixado := (SE2->E2_SALDO == 0)
            AAdd(aCSVData[__EnumIndex()], iif(lBaixado, "Baixado", "Não Baixado"))
        Else
            AAdd(aCSVData[__EnumIndex()], "Não Encontrado")
        EndIf
    Next

    RestArea(aArea)

    // Adiciona cabeçalho
    AAdd(aHeader, "Status")
    addHeader(aHeader, aCSVData)

    // Exibe grid
    ShowCSVGrid(aCSVData)
Return

// ---------------- Funções Auxiliares ----------------

Static Function ShowCSVGrid(aCSVData)
    Local n, cTitulo := "Visualização CSV",i
    Local aFields := {}
    Local cAliasTemp := GetNextAlias()
    Local oTempTable := FwTemporaryTable():New(cAliasTemp)
    Private oDlg, oBrowse

    If Empty(aCSVData)
        MsgStop("Nenhum dado encontrado.", "Aviso")
        Return
    EndIf

    // Define campos dinamicamente
    For n := 1 To Len(aCSVData[1])
        AAdd(aFields, {aCSVData[1][n], "C", 50, 0}) // genérico: texto até 50 chars
    Next

    oTempTable:SetFields(aFields)
    oTempTable:Create()

    // Insere dados
    For n := 2 To Len(aCSVData)
        Reclock(cAliasTemp, .T.)
        For i := 1 To Len(aFields)
            (cAliasTemp)->&(aFields[i][1]) := aCSVData[n][i]
        Next
        (cAliasTemp)->(MsUnlock())
    Next

    // Cria tela
    oDlg := MSDialog():New(0,0,600,800,cTitulo,,,,,,,,,.T.)
    oBrowse := FWBrowse():New()
    oBrowse:SetOwner(oDlg)
    oBrowse:SetAlias(cAliasTemp)
    oBrowse:SetDataTable()
    oBrowse:SetDescription("Dados do CSV")
    oBrowse:Activate()
    oDlg:Activate()
Return

Static Function addHeader(aHeader, aCSVData)
    ASize(aCSVData, Len(aCSVData)+1)
    AIns(aCSVData, 1)
    aCSVData[1] := aHeader
Return
