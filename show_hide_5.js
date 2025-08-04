/*	Alternierendes Anzeigen und Verstecken eines Elements e.
	Weiterhin wechselt entsprechend des aktuellen Zustands von e
	der Textinhalt des Elements t.
	param eID		Identifier des Elements e
	param	tID		Identifier des Elements t
	param	showTxt	Text für t, wenn e 'show'
	param	hideTxt	Text für t, wenn e 'hide'
	*/ 
function showhide(eID, tID, showTxt, hideTxt) {
	var doc = this.document;
	var e = doc.getElementById(eID);
	var t = doc.getElementById(tID);
	
	var currDisplay = getStyle(e,'display');
	if(currDisplay=='none') {
		setStyle(e,'display','block');
		setText(t,showTxt);
	}
	else {
		setStyle(e,'display','none');
		setText(t,hideTxt);
	}
		
	/* DEBUG
	setStyle(e,'color','#aabbcc');
	alert(e.getAttribute('style'));
	
	setStyle(e,'display','inline');
	alert(e.getAttribute('style'));
	
	setStyle(e,'display','block');
	alert(e.getAttribute('style'));
	
	setStyle(e,'color','#000000');
	alert(e.getAttribute('style'));
	
	setStyle(e,'cursor','crosshair');
	alert(e.getAttribute('style'));

	setStyle(e,'display','inline');
	alert(e.getAttribute('style'));	
	*/
}


function getStyle(elem, style) {
	var styleAttr = elem.getAttribute('style');
	if(styleAttr) {
		var re = new RegExp(style+'\\s*:\\s*(.*)\\s*;');
		styleAttr.match(re);
		return RegExp.$1;
	}
	else return false;
}

function setStyle(elem, style, value) {
	var styleAttr = elem.getAttribute('style');
	if(styleAttr) {
		if(styleAttr.match(new RegExp(style+'\\s*:'))) {
			var re = new RegExp(style+'\\s*:\\s*[^;]*\\s*;');
			elem.setAttribute('style',styleAttr.replace(re,style+':'+value+';'));
		}
		else elem.setAttribute('style',styleAttr+';'+style+':'+value);
	}
	else elem.setAttribute('style',style+':'+value);
}

/*	Setzt das erste Unterelement (muss ein Textknoten sein!)
	eines Elements elem.
	param	elem		das betrachtete Element
	param txt		String für den Textknoten
	*/
function setText(elem, txt) {
	elem.firstChild.nodeValue = txt;
}
	
