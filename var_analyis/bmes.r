#% Copyright (C) 2022 by Ahmet Sacan 
#General utility functions

io_isfileordir=function(path){
  return(file.exists(path)||dir.exists(path));
}

#if basedir itself is a relative path, we'll resolve it using here::here().
io_resolvepath=function(path,basedir=NULL){
  if(grepl('^[a-zA-Z]:',path)){ return(path); }
  if(grepl('^/',path)){ return(path); }

  #try both getwd and here::here(), prefer existing file/folder. if both are absent, prefer here::here().
  if(is.null(basedir)){
    cwdir = getwd();
    source('util.r'); installpackageifmissing('here');
    heredir = here::here();

    cwpath = file.path(cwdir,path);
    herepath = file.path(heredir,path);
    if(cwpath != herepath){
      if(io_isfileordir(herepath)){
        if(io_isfileordir(cwpath)){
          warning(sprintf('Path [%s] can be resolved relative to both cwd [%s] and here::here [%s], because a file or directory exists in both destinations. Using here::here path.\n',path,cwpath,herepath));
        }
        return(herepath);
      }
      else if(io_isfileordir(cwpath)){ return(cwpath); }
    }
    return(herepath);
  }
  if(basedir=='' || basedir=='.' || basedir=='../' || basedir=='..\\'){
    source('util.r'); installpackageifmissing('here');
    basedir=here::here(basedir); 
  }
  return(file.path(basedir,path)); 
}

###############################################################
#https://conjugateprior.org/2015/06/identifying-the-os-from-r/
#erturn windows|osx|linux
sys_os = function(){
  sysinf = Sys.info()
  if (!is.null(sysinf)){
    os = sysinf['sysname']
    if (os == 'Darwin') os = "osx"
  }
  else {
    os = .Platform$OS.type
    if (grepl("^darwin", R.version$os)) os = "osx"
    else if (grepl("linux-gnu", R.version$os)) os = "linux"
  }
  return(tolower(os))
}
sys_iswindows=function(){ return(sys_os()=='windows'); }

###############################################################
sys_open=function(file){
  if(grepl('"',file,fixed=T)) stop('File should not contain a quote character.');
  if(sys_os()=='windows')   cmd=paste0('open "',file,'"')
  else if(ismac) cmd=paste0('open "',file,'"')
  else cmd=paste0('xdg-open "',file,'"')
  cat(sprintf("running command [ %s ] ...\n",cmd))
  system(cmd,wait=F);
}

###############################################################
xls_write=function(file,d,open=F,...){
  source('util.r'); installpackageifmissing('openxlsx');
  if(file.exists(file)){
    wb=openxlsx::loadWorkbook(file);
    openxlsx::writeData(wb, sheet=1,d, ...)
    openxlsx::saveWorkbook(wb, file, overwrite=T)
  }
  else  openxlsx::write.xlsx(d,file,...);
  if(open) sys_open(file);
}





###############################################################
hasnegative=function(v){
  return(any(v<0 & !is.na(v)));
}

###############################################################
data_Icols=function(d,cols=NULL){
  if(is.null(cols)){
    if(ncol(d)==0){
      warning('Empty data matrix, hence no numerical columns.\n');
      return(c());
    }
    return(1:ncol(d));
  }
  else if(is.logical(cols)){ return(which(cols)); }
  else if(is.character(cols)&&length(cols)==1 && cols=='__NUMERIC__'){ return(which(unlist(lapply(d, is.numeric)))); }
  else if(is.character(cols)){
    out=integer(length(cols));
    for(i in 1:length(cols)){
      col=cols[i];
      ind=which(colnames(d)==col);
      if(length(ind)==0){
        stop(paste0('Cannot find column name [',col,'].'));
      }
      else if(length(ind)>1){ warning(paste0('Multiple column names match [',col,'].\n')); }
      out[i]=ind[1];
      out=c(out,ind[-1]);
    }
    return(out);
  }
  return(cols);
}


###############################################################
#if s is a single text containing comma(s), split into list.
iscsvtext=function(s){
  return(is.character(s) && length(s)==1&&grepl(',',s,fixed=T));
}
###############################################################
ensurecsvlist=function(s, alloweditems=NULL){
  if(length(s)==1 && s=='') return(c());
  if(iscsvtext(s)){
    s=unlist(strsplit(s,','));
  }
  if(!is.null(alloweditems)){
    #Check for any invalid/unsupported alloweditems
    notfound=setdiff(s,alloweditems)
    if(length(notfound) > 0 ){
      stop(paste0('Invalid type: ["', paste(notfound, collapse = ", "), '"',']'))
    }
  }

  return(s);
}


###############################################################
installpackageifmissing = function( package ) {
 package=ensurecsvlist(package);
 if(length(package)>1){
    for(pack in package){
       installpackageifmissing(pack);
    }
 }
 else{
    package = package[!(package %in% installed.packages()[,"Package"])]
    if(length(package)){ 
      message(cat('Installing ',package,'...'))
      install.packages(package,dependencies = TRUE,repos = "http://cran.us.r-project.org")
    }
    #lapply(package, require, character.only=T)
 }
}
###############################################################
installpackageifmissing_bioc = function( package ) {
 installpackageifmissing('BiocManager')
 package = package[!(package %in% installed.packages()[,"Package"])]
 if(length(package)){ 
   message(cat('Installing ',package,'...'))
   BiocManager::install(package,ask=FALSE)
 }
 #lapply(package, require, character.only=T)
}


###############################################################
username=function(){
	if(sys_iswindows()){ return(Sys.getenv('USERNAME')); }
  else{ return(Sys.getenv('USER')); }
}
userhomedir=function(){	return(fs::path_home()); }
userdownloaddir=function(){ return(paste0(userhomedir(),'/Downloads')); }

###############################################################
parsefilepath=function(path){
	dir=dirname(path);
	name=basename(path);
	namenoext=tools::file_path_sans_ext(name);
	ext=tools::file_ext(name);
	return(list(dir=dir,name=name,namenoext=namenoext,ext=ext));
}

###############################################################
strcmp=function(s,t){ return(s==t); }
strcmpi=function(s,t){ return(tolower(s)==tolower(t)); }
strrep=function(str,find,rep){
	return(gsub(find,rep,str,fixed=T));	
}
regexprep=function(str,find,rep){
	return(gsub(find,rep,str));	
}

###############################################################
io_filesize=function(file){
	if(!file.exists(file)){ return(0); }
	else{ return(file.size(file)); }
}
io_isfileandnotempty=function(file){
	return(file.exists(file) && file.size(file));
}

###############################################################
sanitizefilename=function(file){
#%in case filename is truncated by other functions, reverse the path. This
#%is useful when a url is being converted into a file.
	if(grepl('[/\\\\]',file)){
		file=gsub('\\\\','/',file);
		ofile=parsefilepath(file);
		dir=regexprep('https?://','',ofile$dir);
		dir=paste(rev(strsplit(dir,'/')),collapse='/');
		file=paste0(ofile$name, ofile$dir, '.', ofile$ext);
	}
	file=regexprep(file,'[^-a-zA-Z0-9_. ]','.');
	if(file=='.'){ file='_'; }
	else if(file=='..'){ file='__'; }
	else{ file=regexprep(file,'[.][.]+','.'); }
	if(file==''){ file='noname'; }
	return(file);
}
bmes_tempdir=function(){
	dir=paste0(tempdir(),'/bmes');
	if(!file.exists(dir)){ dir.create(dir); }
	return(dir);
}
###############################################################
http_httr2=function(url,method=NULL,path=NULL){
	installpackageifmissing('httr2')
	library(httr2)
	req=request(url) |> req_options(ssl_verifypeer = 0);
	if(!is.null(method)){ req=req_method(req,method); }
	resp=req_perform(req,path=path);
	return(resp);
}
downloadurl=function(url,file=NULL,overwrite=F){
    if(!grepl('^(https?://|ftps?://)',url)){
      if(is.null(file)||url==file) return(url);
      if(!overwrite && io_isfileandnotempty(file)) return(file);
      file.copy(url,file,overwrite = T);
      return(file);
    }
    if(is.null(file)){ file=paste0(userdownloaddir(), '/', sanitizefilename(url)); }
    else if(grepl('/$',file)){ file=paste0(file,'/', sanitiziefilename(url)); }

    if(!overwrite && io_isfileandnotempty(file)) return(file);
    
    file=gsub('//+','/',gsub('\\\\','/',file));
    if(!grepl('/',file)){
      file=paste0(userdownloaddir(),'/',file);
      if(!overwrite && io_isfileandnotempty(file)) return(file);
      file=gsub('//+','/',gsub('\\\\','/',file));
    }

  warning(sprintf('--- NOTICE: Attempting to download & save url [ %s ] to file [ %s ] ...\n',url,file));

  ofile=parsefilepath(file);
  if(ofile$dir==''){ tmpfile=paste0('.download.',ofile$name); }
  else{ tmpfile=paste0(ofile$dir,'/.download.',ofile$name); }

  #if(download.file(url,tmpfile,timeout=9999999) != 0){ stop(sprintf('Failed to download url [%s] to file [%s]\n',url,tmpfile)); }
  http_httr2(url,path=tmpfile);

  file2=strrep(strrep(tmpfile,'\\','/'), '//' ,'/');
  if(sys_iswindows()&&!strcmpi(file2,file)||!sys_iswindows()&&!strcmp(file2,file)){
    file.rename(file2,file);
  }
  return(file);
}


###############################################################
sys_computername = function(){
  installpackageifmissing('stringr')
  ret=unname(unlist(Sys.info()['nodename']));
  ret=stringr::str_replace(ret,'\\..*','');
  return(tolower(ret));
}

sys_issacan = function(){
  return(str_isprefix(sys_computername(),'sacan'));
}
sys_issacanlap = function(){
  return(str_isprefix(sys_computername(),'sacanlap'));
}
###############################################################
hwheader=function(){
  # Get the current date and time in the format 'yy-mm-dd HH:MM:SS'
  date = format(Sys.time(), "%y-%m-%d %H:%M:%S")
  cat(sprintf("%s %s@%s\n", date, username(), sys_computername()))
  warning('bmes.diskusage() is not available in R. Run bmes.hwheader() in Matlab to check your disk usage and other checks.\n')
}
bmes.hwheader=hwheader;