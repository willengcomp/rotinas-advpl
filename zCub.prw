#Include "TOTVS.ch"
#Include "RWMAKE.ch"

/*/{Protheus.doc} zCub
    Função para cálculo de cubagem.
    @type  Function
    @author Will
    @since 20/03/2026
/*/

User Function zCub()
    Local nCubagem := 0
    Local cCodProd := SB1->B1_COD
    Local cFilSB5 := xFilial("SB5")

    // Busca direta pelos campos da SB5 vinculada à SB1 atual
    nComp := Posicione("SB5", 1, cFilSB5 + cCodProd, "B5_COMPRLC")
    nAltu := Posicione("SB5", 1, cFilSB5 + cCodProd, "B5_ALTURLC")
    nLarg := Posicione("SB5", 1, cFilSB5 + cCodProd, "B5_LARGLC")

    // Calcula a cubagem (L x A x C)
    nCubagem := (nComp * nAltu * nLarg)
    
    // caso as medidas na SB5 estejam em milímetros.
    //nCubagem := nCubagem / 1000000

Return nCubagem
