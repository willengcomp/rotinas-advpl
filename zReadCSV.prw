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
    Local oDlg, oBtnProc, oBtnFile 
    Local cFilePath := "Selecione o arquivo CSV"
    
    private oSay
    private oFont
    private oFontPadr := TFont():New('Arial',,-12)
    private nLabelLin, nLabelCol, nLabelLar, nLabelAlt
    private cBtnFile := "Procurar CSV"
    private cBtnProc := "Processar CSV"
    private bBtnFile := {|| cFilePath := tFileDialog("CSV files (*.csv)","Seleção de Arquivos",,,.F.,), oSay:SetText(cFilePath)}
    private bBtnProc := {|| iif(cFilePath != "Selecione o arquivo CSV", process(cFilePath,oDlg), fwAlertInfo("Por favor, selecione um arquivo CSV antes de processar.", "Aviso"))}
    private nBtnLin, nBtnCol, nBtnLar, nBtnAlt
    private nBtnLinPro, nBtnColPro, nBtnLarPro, nBtnAltPro
    Private oBrowse

    // Cria tela inicial
    oDlg := MSDialog():New(1000,1000,1800,2600,"Importação de CSV",,,,,CLR_BLACK,CLR_WHITE,,,.T.)

    //criando uma camada de fundo
    oFwLayer := FwLayer():New()
    oFwLayer:init(oDlg,.F.)

    //adiciona linhas na camada de fundo
    oFWLayer:addLine("HEADER", 010, .F.)
    oFWLayer:addLine("BODY",  090, .F.)

    //Adicionando as colunas das linhas
    oFWLayer:addCollumn("FILEPATH",    050, .T., "HEADER")
    oFWLayer:addCollumn("SEACHBTN",    025, .T., "HEADER")
    oFWLayer:addCollumn("PROCESSBTN",  025, .T., "HEADER")

    oFWLayer:addCollumn("CSVGRID",     100, .T., "BODY")
    
    //Criando os paineis
    oPanHeader  := oFWLayer:GetColPanel("FILEPATH"  , "HEADER")
    oPanSch     := oFWLayer:GetColPanel("SEACHBTN"  , "HEADER")
    oPanProc    := oFWLayer:GetColPanel("PROCESSBTN", "HEADER")
    oPanGrid    := oFWLayer:GetColPanel("CSVGRID"   ,   "BODY")    

    //dimensoes do label
    nLabelLin := 10
    nLabelCol := 10
    nLabelLar := 500
    nLabelAlt := 25

    // Cria Fonte para visualização
    oFont := TFont():New('Courier new',,-18,.T.)
    oSay  := TSay():New(nLabelLin,nLabelCol,{||cFilePath},oDlg,,oFont,,,,.T.,CLR_RED,CLR_WHITE,nLabelLar,nLabelAlt)

    //fimensoes dos botoes
    nBtnLin := 2
    nBtnCol := 1
    nBtnLar := 150
    nBtnAlt := 20

    //fimensoes dos botoes
    nBtnLinPro := 2
    nBtnColPro := 50
    nBtnLarPro := 140
    nBtnAltPro := 20

    // Botão Procurar
    oBtnFile := TButton():New(nBtnLin,nBtnCol,cBtnFile,oDlg,bBtnFile, nBtnLar,nBtnAlt,,oFontPadr, .T.)

    // Botão Processar
    oBtnProc := TButton():New(nBtnLinPro,nBtnColPro,cBtnProc,oDlg,bBtnProc, nBtnLarPro,nBtnAltPro,,oFontPadr, .T.)

    oDlg:Activate()

    //seleciona o arquivo CSV
    //cOrigFile := tFileDialog("CSV files (*.csv)", 'selecao de arquivos',,,.F.,)

    //Se o arquivo for selecionado

    
Return 

static function process(cFilePath,oPanProc)
    local aArea := GetArea()
    //local cOrigFile := ""
    local oFile
    local aCSVData := {}
    local cLine
    local cBaixado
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
    

    if ! Empty(cFilePath)
        //atualiza o campo com o caminho do arquivo
        //oSay  := TSay():New(nLabelLin,nLabelCol,{||cOrigFile},oDlg,,oFont,,,,.T.,CLR_RED,CLR_WHITE,nLabelLar,nLabelAlt)
        //Lê o conteúdo do arquivo CSV
        oFile := FwFileReader():New(cFilePath)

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
            If SE2->(DbSeek(xFilial("SE2") + cPrefixo + aNum[n]))
                If (aNum[n] == SE2->E2_NUM) 
                    If(SE2->E2_SALDO == 0)
                        //AAdd(aCSVData, lBaixado)
                        cBaixado := "Titulo baixado"
                        AAdd(aCSVData[n], cBaixado)
                    Else
                        If (SE2->E2_SALDO < SE2->E2_VALOR)
                            //"Título parcialmente baixado"
                            cBaixado := "Titulo parcialmente baixado"
                        Else
                            //"Título não baixado"
                            cBaixado := "Titulo nao baixado"
                        EndIf

                        // Acrescenta a coluna lBaixado em cada linha do CSV
                        AAdd(aCSVData[n], cBaixado)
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
        ShowCSVGrid(aCSVData, oPanHeader, oPanProc, oPanGrid,oPanSch)
    else
        MsgStop("Arquivo não selecionado.", "Selecione um arquivo CSV")
        return
    endif
    //AAdd(aHeader, "Baixado")
    //addHeader(aHeader,aCSVData)
    //ShowCSVGrid(aCSVData, oDlg)
return

Static Function ShowCSVGrid(aCSVData,oPanHeader, oPanProc, oPanGrid,oPanSch)
    //Local aCSVData := readCSV()
    Local n
    Local aCols := {}
    //Local cTitulo := "Visualização de Dados CSV"
    Local aFields := {}
    Local aTam := {}
    Local cAliasTemp	:= GetNextAlias()
    Local oTempTable	:= FwTemporaryTable():New(cAliasTemp)
    
    //Private oDlg
    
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
            (cAliasTemp)->&(aFields[7][1]) := aCSVData[n][7]

            //(cAliasTemp)->&(aFields[7][1]) := iif(aCSVData[n][7] == .T., "Titulo Baixado", "Titulo nao baixado")
			(cAliasTemp)->(MsUnlock())
	Next

   

    //Cria o Dialog
    //oDlg := MSDialog():New(0,0,600,800,cTitulo,,,,,,,,,.T.)
    
    if Type('oBrowse') != 'U'
        oBrowse:Destroy()
    endif
    // Cria o browse
    oBrowse := FWBrowse():New()
    oBrowse:SetOwner(oPanGrid)  
    oBrowse:addLegend("Upper(AllTrim("+ cAliasTemp + "->BAIXADO)) == 'TITULO BAIXADO'", 'RED','Titulo Baixado' , '1')
    oBrowse:addLegend("Upper(AllTrim("+ cAliasTemp + "->BAIXADO)) == 'TITULO PARCIALMENTE BAIXADO'", 'BLUE','Titulo Parcialmente Baixado' , '1')
    oBrowse:addLegend("Upper(AllTrim("+ cAliasTemp + "->BAIXADO)) == 'TITULO NAO BAIXADO'", 'GREEN','Titulo Não Baixado' , '1')
    oBrowse:SetAlias(cAliasTemp)
    oBrowse:SetDataTable()
    oBrowse:SetColumns(aCols)    // Define as colunas
    oBrowse:aColumns[1]:cTitle := "Status do Título"
    oBrowse:SetDescription("Dados do CSV") // Título da tela
    
    // Exibe a tela
    oBrowse:Activate()
   // oDlg:Activate(,,,.T.,{|| },,{|| } )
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
        aTam := {27, 0}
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
