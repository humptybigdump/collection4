function popupImageWindow(xhtmlURI,imgURI, opt) {		
	img = new Image();
	img.src = imgURI;
	dimensions = 'innerHeight='+img.height+',innerWidth='+img.width;
	options = (opt==null) ? dimensions : dimensions+','+opt;
	window.open(xhtmlURI,'_blank',options);
}