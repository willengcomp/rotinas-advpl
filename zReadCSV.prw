#Include "TOTVS.ch"
#Include "RWMAKE.ch"

//funcao para ler arquivo CSV e retornar um vetor com os dados
/*/{Protheus.doc} readCSV
(long_description)
@type user function
@author Will
@since 22/01/2026
@version 1.0
@see (links_or_references)
    @history 22/01/2026, Will, construcao inicial do programa
/*/
User Function readCSV()
    local aArea := GetArea()
    local cOrigFile := ""
    local oFile
    local aCSVData := {}
    local cLine
    local lBaixado := .F.
    Local cAlias   := "SE2"
    local aNum := {}
    local aAux := {}
    local aHeader := {}
    local nLinha := 0
    local n := 1
    local cTipo := SE2->E2_TIPO
    local cParcela := SE2->E2_PARCELA
    local cFornec := SE2->E2_FORNECE
    local cPrefixo := SE2->E2_PREFIXO
    local cLoja := SE2->E2_LOJA   
    local nCodMov := 0
    
    //seleciona o arquivo CSV
    cOrigFile := tFileDialog("CSV files (*.csv)", 'selecao de arquivos',,,.F.,)

    //Se o arquivo for selecionado
    if ! Empty(cOrigFile)
        //Lê o conteúdo do arquivo CSV
        
        oFile := FwFileReader():New(cOrigFile)

        if oFile:Open()
            while oFile:HasLine()
                ++nLinha
                cLine := oFile:GetLine()
                if nLinha == 1
                //pega o cabecalho
                aHeader := strtokarr2(cLine, ";",.T.)
                //procura o indice da coluna 'CodigoMovimento'
                nCodMov := aScan(aHeader, {|valor| upper(valor) == "CODIGOMOVIMENTO"})
                    if nCodMov == 0
                        fwAlertInfo("O arquivo selecionado não contém a coluna 'CodigoMovimento' no cabeçalho.", "Erro de Formato")
                        return
                    endif
                else
                    //pula a primeira linha (cabeçalho)
                    aAux := strtokarr2(cLine, ";",.T.)
                    aAdd(aCSVData, aAux)
                endif
            end
            oFile:Close()
        endif
        
        //extrai a coluna de numeros dos arquivos
        aEval(aCSVData, {|linha| aAdd(aNum, linha[nCodMov])}) 

        //consulatar a tabla SE2 para verificar se o arquivo foi baixado
        DbSelectArea(cAlias)    
        DbSetOrder(1)

        For n := 1 to len(aNum)
            If SE2->(DbSeek(xFilial("SE2") + cPrefixo + aNum[n] + cParcela + cTipo + cFornec + cLoja))
                If (aNum[n] == SE2->E2_NUM) 
                    If(SE2->E2_SALDO != 0)
                        //AAdd(aCSVData, lBaixado)
                        AAdd(aCSVData[n], lBaixado)
                    Else
                        lBaixado := .T.
                        // Acrescenta a coluna lBaixado em cada linha do CSV
                        AAdd(aCSVData[n], lBaixado)
                    EndIf
                EndIf
            Else
                //"Título não encontrado "
                AAdd(aCSVData[n], nil)
            EndIf
        next

        RestArea(aArea)
        //return aCSVData
        AAdd(aHeader, "Baixado")
        addHeader(aHeader,aCSVData)
        ShowCSVGrid(aCSVData)
    else
        MsgStop("Arquivo não selecionado.", "Selecione um arquivo CSV")
        return
    endif
    AAdd(aHeader, "Baixado")
    addHeader(aHeader,aCSVData)
    ShowCSVGrid(aCSVData)
Return 

#Include "TOTVS.ch"

Static Function ShowCSVGrid(aCSVData)
    //Local aCSVData := readCSV()
    Local n
    Local aCols := {}
    Local cTitulo := "Visualização de Dados CSV"
    Local aFields := {}
    Local aTam := {}
    Local cAliasTemp	:= GetNextAlias()
    Local oTempTable	:= FwTemporaryTable():New(cAliasTemp)
    
    Private oDlg
    Private oBrowse
    
    If Empty(aCSVData)
        MsgStop("Nenhum dado encontrado no CSV.", "Aviso")
        Return
    EndIf

    // Define os campos com base no cabeçalho do CSV        
    for n := 1 to len(aCSVData[1])
        aTam := tam(upper(aCSVData[1][n]))
        AAdd(aFields, aTam) 
    next
    // Definição das colunas do grid (ajuste os nomes conforme seu CSV)
    for n := 1 to len(aCSVData[1])
        AAdd(aCols,  FWBrwColumn():New())
        aCols[n]:SetData( &("{||"+aFields[n][1]+"}") )
		aCols[n]:SetTitle(aFields[n][1])
		aCols[n]:SetSize(aFields[n][3])
		aCols[n]:SetDecimal(aFields[n][4])
    next

    oTempTable:SetFields(aFields)
	oTempTable:AddIndex("1", {aFields[1][1]})
	oTempTable:Create()

    For n := 2 to Len(aCSVData)
        //Insere os dados na tabela temporária
			Reclock(cAliasTemp, .T.)
			(cAliasTemp)->&(aFields[1][1]) := aCSVData[n][1]
            (cAliasTemp)->&(aFields[2][1]) := aCSVData[n][2]
            (cAliasTemp)->&(aFields[3][1]) := ctoD(aCSVData[n][3])
            (cAliasTemp)->&(aFields[4][1]) := val(aCSVData[n][4])
            (cAliasTemp)->&(aFields[5][1]) := val(aCSVData[n][5])
            (cAliasTemp)->&(aFields[6][1]) := val(aCSVData[n][6])
            (cAliasTemp)->&(aFields[7][1]) := iif(aCSVData[n][7] == .T., "Titulo Baixado", "Titulo nao baixado")
			(cAliasTemp)->(MsUnlock())
	Next

   

    //Cria o Dialog
    oDlg := MSDialog():New(0,0,600,800,cTitulo,,,,,,,,,.T.)
    

    // Cria o browse
    oBrowse := FWBrowse():New()
    oBrowse:SetOwner(oDlg)
    oBrowse:SetAlias(cAliasTemp)
    oBrowse:SetDataTable()
    oBrowse:SetColumns(aCols)    // Define as colunas
    oBrowse:SetDescription("Dados do CSV") // Título da tela

    // Exibe a tela
    oBrowse:Activate()
    oDlg:Activate(,,,.T.,{|| },,{|| } )
Return

Static function addHeader (aHeader,aCSVData) 
    //redimenciona o array para adicionar o cabeçalho
    aSize(aCSVData, len(aCSVData)+1)
    //seta a cabeçalho na primeira posição  
    aIns(aCSVData,1)
    //adiciona o cabeçalho
    aCSVData[1] := aHeader
return


Static Function tam(cCSVData)
    Local aNomes := {"CODIGOGW", "CODIGOMOVIMENTO", "DATA DA BAIXA", "ACRESCIMENTO", "DECRESCIMO", "VALOR BAIXADO", "BAIXADO"}
    Local aCampos:= {"E2_TIPO", "E2_NUM", "E2_BAIXA", "E2_ACRESC", "E2_DECRESC", "E2_VALOR", "BAIXADO"}
    Local aResults := {}
    Local aTam := {}
    Local nIdx := 0
    Local cStruct := ""

    nIdx := aScan(aNomes, cCSVData)
    If nIdx == len(aNomes)
        aTam := {18, 0}
    Else
        aTam := tamSX3(aCampos[nIdx])
    EndIf

    Do Case 
        Case aCampos[nIdx] == "E2_TIPO"
            cStruct := "C"
        Case aCampos[nIdx] == "E2_NUM"
            cStruct := "C"
        Case aCampos[nIdx] == "E2_BAIXA"
            cStruct := "D"
        Case aCampos[nIdx] == "E2_ACRESC"
            cStruct := "N"
        Case aCampos[nIdx] == "E2_DECRESC"
            cStruct := "N"
        Case aCampos[nIdx] == "E2_VALOR"
            cStruct := "N"
        Case aCampos[nIdx] == "BAIXADO"
            cStruct := "C"
    EndCase

    aResults := {aCampos[nIdx],cStruct, aTam[1], aTam[2]}
Return aResults
