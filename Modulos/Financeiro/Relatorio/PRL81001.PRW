#Include 'Protheus.ch'
#Include 'Topconn.ch'

User Function PRL81001()
	Local cHtml   					:= ""
	Local cPasta  					:= GetTempPath()
	Local cNomeArquivo 			:= "rel_debitnote_" + dToS(Date()) + "_" + StrTran(Time(), ":", "-") + ".html"
	Local cCaminhoCompleto 	:= cPasta + cNomeArquivo
	Local aDados 						:= {}
	Local aEstado 					:= {}
	Local cTipoNota 				:= ''
	Local cNomeForCli 			:= ''
	Local cCnpjCpf 					:= ''
	Local cEndereco 				:= ''
	Local cBairro						:= ''
	Local cCep 							:= ''
	Local cChave 						:= ''
	Local cLogo           	:= "https://i.ibb.co/qFy9hxqz/logo-hpe-1.png"
	Local cAssinatura   		:= "https://i.ibb.co/ks1Xj0Qn/assinatura-nd-1.png"
	Local aTxtGeralHtml 		:= ""
	Local aTxtSwiftHtml 		:= ""
	Local aAllusers 				:= FWSFALLUSERS()
	Local cEmail 						:= ""
	Local cNome             := ""


	nPos := aScan(aAllusers, {|x| AllTrim(Upper(x[3])) == AllTrim(Upper(Z22_XUSER))})

	If nPos > 0
		cNome  := aAllusers[nPos][4]
		cEmail := aAllusers[nPos][5]
		ConOut( "Usuário encontrado na posição: " + cValToChar(nPos) + CRLF + "E-mail: " + cEmail)
	Else
		ConOut( "Usuário " + cBusca + " não encontrado no array.")
	EndIf

	If !ValidaDadosZ22()
		Return
	EndIf

	If !Finfo(@aDados)
		MsgStop("Erro ao buscar dados da empresa!", "Erro")
		Return
	EndIf

	aEstado := FWGetSX5("12", aDados[6])

	If Z22_XTP == 'NC'
		cTipoNota := EncodeUTF8("NOTA DE CRÉDITO", "cp1252")
	Else
		cTipoNota := EncodeUTF8("NOTA DE DÉBITO", "cp1252")
	EndIf

	If (UPPER(Z22_XDESTI) == UPPER('F'))
		cChave := FWxFilial('SA2') + Z22_XCOD + Z22_XLOJA
		DbSelectArea("SA2")
		SA2->(DbSetOrder(1))
		If SA2->(MsSeek(cChave))
			cNomeForCli 	:= Alltrim(SA2->A2_NOME)
			cCnpjCpf 		:= Alltrim(SA2->A2_CGC)
			cEndereco 		:= Alltrim(SA2->A2_END)
			cBairro 		:= Alltrim(SA2->A2_BAIRRO)
			cCep 			:= Alltrim(Transform(SA2->A2_CEP,"@R 99999-999"))
		EndIf
		SA2->(DbCloseArea())
	Else
		cChave := FWxFilial('SA1') + Z22_XCOD + Z22_XLOJA
		DbSelectArea("SA1")
		SA1->(DbSetOrder(1))
		If SA1->(MsSeek(cChave))
			cNomeForCli 	:= Alltrim(SA1->A1_NOME)
			cCnpjCpf 		:= Alltrim(SA1->A1_CGC)
			cEndereco 		:= Alltrim(SA1->A1_END)
			cBairro 		:= Alltrim(SA1->A1_BAIRRO)
			cCep 			:= Alltrim(Transform(SA1->A1_CEP,"@R 99999-999"))
		EndIf
		SA1->(DbCloseArea())
	EndIf

	DbSelectArea('Z22')

	aTxtGeralHtml := GeraTextoGeral(Z22_XMETXT)
	aTxtSwiftHtml := GeraTextoGeral(Z22_XMESWI)

	cHtml := GeraHtmlCompleto(cTipoNota, aDados, aEstado, cLogo, cAssinatura, cNomeForCli, cCnpjCpf, cEndereco, cBairro, cCep, aTxtGeralHtml, aTxtSwiftHtml,cEmail,cNome)

	If MemoWrite(cCaminhoCompleto, cHtml)
		ShellExecute("OPEN", cCaminhoCompleto, "", "", 1)
		MsgInfo("Relatório gerado com sucesso!", "Sucesso")
	Else
		MsgStop("Erro ao gerar o arquivo HTML!", "Erro")
	EndIf

Return

Static Function ValidaDadosZ22()
	If Empty(Z22_XCOD)
		MsgStop("Campo Código está vazio!", "Erro")
		Return .F.
	EndIf
	If Empty(Z22_XDESTI)
		MsgStop("Campo Destino está vazio!", "Erro")
		Return .F.
	EndIf
Return .T.

Static Function GeraHtmlCompleto(cTipoNota, aDados, aEstado, cLogo, cAssinatura, cNomeForCli, cCnpjCpf, cEndereco, cBairro, cCep, aTxtGeralHtml, aTxtSwiftHtml, cEmail, cNome)
	Local cHtml := ""

	cHtml += '<?xml version="1.0" encoding="UTF-8"?>' + CRLF
	cHtml += '<!DOCTYPE html>' + CRLF
	cHtml += '<html lang="pt-BR">' + CRLF
	cHtml += '<head>' + CRLF
	cHtml += '	<meta charset="UTF-8" />' + CRLF
	cHtml += '	<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>' + CRLF
	cHtml += '	<meta name="viewport" content="width=device-width, initial-scale=1.0" />' + CRLF
	cHtml += '	<title>' + cTipoNota + '</title>' + CRLF
	cHtml += GeraEstilosCSS() + CRLF
	cHtml += '</head>' + CRLF
	cHtml += '<body>' + CRLF
	cHtml += '<div class="container">' + CRLF
	cHtml += GeraHeader(cLogo, cTipoNota, aDados, aEstado) + CRLF
	cHtml += GeraMainContent(cNomeForCli, cCnpjCpf, cEndereco, cBairro, cCep, aTxtGeralHtml, aTxtSwiftHtml) + CRLF
	cHtml += GeraFooter(cAssinatura, cEmail, cNome) + CRLF
	cHtml += '</div>' + CRLF
	cHtml += GeraScriptJavaScript() + CRLF
	cHtml += '</body>' + CRLF
	cHtml += '</html>' + CRLF

Return cHtml

Static Function GeraEstilosCSS()
	Local cCSS := ""
	cCSS += '<style>' + CRLF
	cCSS += '* { margin: 0; padding: 0; box-sizing: border-box; }' + CRLF
	cCSS += '@media print { @page { size: A4; margin: 20mm 15mm 20mm 15mm; } body { width: 210mm; height: 297mm; } .no-print { display: none; } }' + CRLF
	cCSS += 'body { font-family: "Arial", "Helvetica", sans-serif; background-color: #f5f5f5; color: #333; line-height: 1.6; }' + CRLF
	cCSS += '.container { max-width: 900px; margin: 0 auto; background-color: white; padding: 20px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }' + CRLF
	cCSS += 'h1, h2, h3 { margin: 10px 0; color: #222; }' + CRLF
	cCSS += 'p { margin: 5px 0; font-size: 14px; letter-spacing: 0.5px; }' + CRLF
	cCSS += '.box-header { display: flex; justify-content: space-between; align-items: center; gap: 20px; margin: 0 0 20px 0; padding: 20px; border: 2px solid #000; flex-wrap: wrap; }' + CRLF
	cCSS += '.box-left-header { display: flex; flex-direction: column; align-items: center; gap: 10px; flex: 1; min-width: 200px; }' + CRLF
	cCSS += '.box-left-header img { max-width: 150px; height: auto; }' + CRLF
	cCSS += '.text-header-1 { font-size: 12px; font-weight: bold; text-align: center; }' + CRLF
	cCSS += '.text-header-2 { font-size: 10px; font-weight: 800; font-style: oblique; text-align: center; color: #3b3939; font-family: monospace; }' + CRLF
	cCSS += '.box-header-center { font-size: 28px; font-weight: bold; text-align: center; flex: 1; min-width: 200px; color: #d32f2f; }' + CRLF
	cCSS += '.box-right-header { display: flex; flex-direction: column; text-align: right; flex: 1; min-width: 200px; gap: 5px; }' + CRLF
	cCSS += '.box-text-right p { font-size: 10px; font-weight: bold; margin: 2px 0; }' + CRLF
	cCSS += '.main-container { margin: 10px 0; }' + CRLF
	cCSS += '.main-box1 { display: flex; flex-wrap: wrap; gap: 20px; margin-bottom: 10px; }' + CRLF
	cCSS += '.main-subox-1, .main-subox-2 { flex: 1; min-width: 250px; display: flex; flex-direction: column; gap: 10px; }' + CRLF
	cCSS += '.main-subox-2 { justify-content: space-between; align-items: flex-end; }' + CRLF
	cCSS += '.main-subox-end { padding: 20px; background-color: #f9f9f9; border: 1px solid #e0e0e0; border-radius: 5px; margin: 15px 0; }' + CRLF
	cCSS += '.main-txt-default { margin: 10px 0; padding: 15px; background-color: #fafafa; border-left: 4px solid #2196F3; border-radius: 3px; }' + CRLF
	cCSS += '.main-txt-default p { font-size: 12px; font-style: italic; text-align: justify; color: #555; }' + CRLF
	cCSS += 'footer { margin-top: 10px; padding-top: 20px; border-top: 2px solid #FFF; }' + CRLF
	cCSS += '.signature-footer { display: flex; justify-content: center; margin: 20px 0; }' + CRLF
	cCSS += '.signature-box { width: 100%; max-width: 400px; text-align: center; }' + CRLF
	cCSS += '.signature-box img { max-width: 100%; height: auto; }' + CRLF
	cCSS += '.signature-footer-data { display: flex; flex-wrap: wrap; justify-content: space-around; gap: 15px; margin: 20px 0; font-size: 10px; }' + CRLF
	cCSS += '.signature-footer-email { text-align: center; margin-top: 05px; font-size: 11px; }' + CRLF
	cCSS += '@media (max-width: 768px) { .container { padding: 15px; } .box-header { flex-direction: column; } .box-header-center { font-size: 22px; } .main-box1 { flex-direction: column; } .main-subox-1, .main-subox-2 { min-width: 100%; } .main-subox-2 { align-items: flex-start; } .signature-footer-data { flex-direction: column; } }' + CRLF
	cCSS += '@media (max-width: 480px) { p { font-size: 12px; } h3 { font-size: 14px; } .box-header { padding: 15px; gap: 10px; } .text-header-1 { font-size: 11px; } }' + CRLF
	cCSS += '</style>' + CRLF
Return cCSS

Static Function GeraHeader(cLogo, cTipoNota, aDados, aEstado)
	Local cHeader := ""
	cHeader += '<header class="box-header">' + CRLF
	cHeader += '<div class="box-left-header"><div><img src="' + cLogo + '" alt="Logo" /></div><div><p class="text-header-1"><strong>' + AllTrim(aDados[3]) + '</strong></p><p class="text-header-2">CNPJ: ' + Alltrim(Transform(aDados[8],"@R 99.999.999/9999-99")) + '</p></div></div>' + CRLF
	cHeader += '<div class="box-header-center">' + cTipoNota + '</div>' + CRLF
	cHeader += '<div class="box-right-header"><div class="box-text-right"><p>Rodovia BR 050, Km 283</p><p>' + Alltrim(aDados[13]) + ' - ' + AllTrim(aDados[5]) + '</p><p>' + AllTrim(aEstado[1][4]) + ' - Brasil</p><p>CEP - ' + Alltrim(Transform(aDados[7],"@R 99999-999")) + '</p></div></div>' + CRLF
	cHeader += '</header>' + CRLF
Return cHeader

Static Function GeraMainContent(cNomeForCli, cCnpjCpf, cEndereco, cBairro, cCep, aTxtGeralHtml, aTxtSwiftHtml)
	Local cMain := ""
	cMain += '<main class="main-container">' + CRLF
	cMain += '<div class="main-box1"><div class="main-subox-1"><h3>DF: <strong>' + AllTrim(Z22_XCODNO) + '</strong></h3><p><strong>' + EncodeUTF8("Código", "cp1252") + ':</strong> ' + AllTrim(Z22_XCOD) + '</p></div><div class="main-subox-2"><p>' + EncodeUTF8("Solic. de Reivindicação:", "cp1252") + ' <strong>' + AllTrim(Z22_XSOLIR) + '</strong></p><p id="data-dinamica"></p></div></div>' + CRLF
	cMain += '<div class="main-subox-end"><p><b>' + AllTrim(Z22_XNOME) + '</b> - <i>' + AllTrim(Z22_XDESCP) + '</i></p><p><strong>CNPJ/CPF:</strong> ' + Alltrim(Transform(cCnpjCpf,"@R 99.999.999/9999-99")) + '</p><p><strong>' + EncodeUTF8("Endereço:", "cp1252") + '</strong> ' + cEndereco + '</p><p><strong>' + EncodeUTF8("Bairro:", "cp1252") + '</strong> ' + cBairro + '</p><p><strong>CEP:</strong> ' + cCep + '</p></div>' + CRLF
	cMain += '<div class="main-txt-default"><p>' + EncodeUTF8(aTxtGeralHtml, "cp1252") + '</p></div>' + CRLF
	cMain += '<div class="main-txt-default"><p>' + EncodeUTF8(aTxtSwiftHtml, "cp1252") + '</p></div>' + CRLF
	cMain += '</main>' + CRLF
Return cMain

Static Function GeraFooter(cAssinatura, cEmail, cNome)
	Local cFooter := ""
	cFooter += '<footer>' + CRLF
	cFooter += '<div class="signature-footer"><div class="signature-box"><img src="' + cAssinatura + '" alt="Assinatura" /><hr style="border: 1px solid black" /><p style="text-align: center; font-size: 12px"><b>Gerente Financeiro</b></p><p style="text-align: center; margin: 15px 0 20px 0; font-size: 12px"><b>HPE AUTOMOTORES DO BRASIL LTDA</b></p></div></div>' + CRLF
	cFooter += '<hr />' + CRLF
	cFooter += '<div class="signature-footer-data"><p style="border-bottom: 1px solid black"><i>*** ' + EncodeUTF8("Nota de Débito Emitida Eletronicamente", "cp1252") + ' ***</i></p><p>' + AllTrim(Z22_XUSER) + '</p><p>' + cNome + '</p></div>' + CRLF
	cFooter += '<div class="signature-footer-email"><p>' + cEmail + '</p></div>' + CRLF
	cFooter += '</footer>' + CRLF
Return cFooter

Static Function GeraScriptJavaScript()
	Local cScript := ""
	cScript += '<script>' + CRLF
	cScript += 'window.onload = function () {' + CRLF
	cScript += 'const dataAtual = new Date();' + CRLF
	cScript += 'const dia = String(dataAtual.getDate()).padStart(2, "0");' + CRLF
	cScript += 'const meses = ["", "Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho", "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro"];' + CRLF
	cScript += 'const mes = meses[dataAtual.getMonth() + 1];' + CRLF
	cScript += 'const ano = dataAtual.getFullYear();' + CRLF
	cScript += 'document.getElementById("data-dinamica").innerHTML = "<strong>" + dia + " de " + mes + " de " + ano + "</strong>";' + CRLF
	cScript += '};' + CRLF
	cScript += '</script>' + CRLF
Return cScript

Static Function GeraTextoGeral(cTextoGeral)
	Local aCodTxt 	:= {}
	Local nI
	Local cTexto 	:= ""
	Local cSwiftHtml := ""

	cTexto := StrTran(AllTrim(cTextoGeral), CRLF, "")
	cTexto := StrTran(cTexto, Chr(13), "")
	cTexto := StrTran(cTexto, Chr(10), "")
	aCodTxt := StrTokArr2(cTexto, ";", .T.)

	For nI := 1 To Len(aCodTxt)
		If !Empty(AllTrim(aCodTxt[nI]))
			cSwiftHtml += '<p>' + AllTrim(aCodTxt[nI]) + '</p>' + CRLF
		EndIf
	Next

Return cSwiftHtml
