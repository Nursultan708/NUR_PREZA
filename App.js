import React,{useRef} from 'react';
import {SafeAreaView,StatusBar,Alert,StyleSheet} from 'react-native';
import {WebView} from 'react-native-webview';
import * as FileSystem from 'expo-file-system/legacy';
import * as Sharing from 'expo-sharing';
import * as Print from 'expo-print';
import * as ImagePicker from 'expo-image-picker';
import html from './studio.generated';
const path=FileSystem.documentDirectory+'nur-preza-4.json';
export default function App(){
 const web=useRef(null),busy=useRef(false),queue=useRef(Promise.resolve());
 function send(name,...args){web.current?.injectJavaScript(`window.${name}(${args.map(x=>JSON.stringify(x)).join(',')});true;`)}
 async function restore(){try{if((await FileSystem.getInfoAsync(path)).exists)send('nurRestore',JSON.parse(await FileSystem.readAsStringAsync(path)))}catch(e){Alert.alert('Не удалось восстановить проект',String(e))}}
 async function receive(event){let data;try{data=JSON.parse(event.nativeEvent.data)}catch{return}
 if(data.type==='autosave'){queue.current=queue.current.catch(()=>{}).then(async()=>{try{await FileSystem.writeAsStringAsync(path,JSON.stringify(data.state));send('nurSaved',true)}catch{send('nurSaved',false)}});return}
 if(busy.current)return;busy.current=true;
 try{if(data.type==='pick'){let result=await ImagePicker.launchImageLibraryAsync({mediaTypes:['images'],allowsMultipleSelection:true,selectionLimit:12,quality:.55,base64:true});if(!result.canceled){let images=result.assets.filter(a=>a.base64).map(a=>'data:image/jpeg;base64,'+a.base64);send('nurPhotos',images,data.where)}return}
 if(!await Sharing.isAvailableAsync())throw Error('Меню отправки недоступно');let uri,options;
 if(data.type==='pptx'){uri=FileSystem.cacheDirectory+'NUR_PREZA-'+Date.now()+'.pptx';await FileSystem.writeAsStringAsync(uri,data.base64,{encoding:FileSystem.EncodingType.Base64});options={mimeType:'application/vnd.openxmlformats-officedocument.presentationml.presentation',UTI:'org.openxmlformats.presentationml.presentation'}}
 else if(data.type==='json'){uri=FileSystem.cacheDirectory+'NUR_PREZA-project.json';await FileSystem.writeAsStringAsync(uri,data.text);options={mimeType:'application/json'}}
 else if(data.type==='pdf'){({uri}=await Print.printToFileAsync({html:data.html,width:960,height:540}));options={mimeType:'application/pdf',UTI:'com.adobe.pdf'}}else return;
 await Sharing.shareAsync(uri,options);
 }catch(e){Alert.alert('Ошибка',String(e.message||e))}finally{busy.current=false}}
 return <SafeAreaView style={styles.root}><StatusBar barStyle="dark-content"/><WebView ref={web} originWhitelist={['*']} source={{html}} onLoadEnd={restore} onMessage={receive} javaScriptEnabled domStorageEnabled onShouldStartLoadWithRequest={r=>r.url==='about:blank'||r.url.startsWith('data:')||r.url.startsWith('file:')} style={styles.root}/></SafeAreaView>;
}
const styles=StyleSheet.create({root:{flex:1,backgroundColor:'#eef4fc'}});
