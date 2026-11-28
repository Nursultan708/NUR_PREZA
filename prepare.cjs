const fs=require('fs');fs.writeFileSync('studio.generated.js','export default '+JSON.stringify(fs.readFileSync('studio.html','utf8'))+';');
