const http = require('https');

function fetchText(url, options = {}) {
  return new Promise((resolve, reject) => {
    const parsedUrl = new URL(url);
    const reqOptions = {
      method: options.method || 'GET',
      hostname: parsedUrl.hostname,
      path: parsedUrl.pathname + parsedUrl.search,
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
        ...options.headers
      }
    };
    
    if (options.body) {
      reqOptions.headers['Content-Type'] = 'application/json';
      reqOptions.headers['Content-Length'] = Buffer.byteLength(options.body);
    }
    
    const req = http.request(reqOptions, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => resolve({ body: data, statusCode: res.statusCode, headers: res.headers }));
    });
    
    req.on('error', reject);
    if (options.body) req.write(options.body);
    req.end();
  });
}

async function run() {
  try {
    const pageHtml = await fetchText('https://elitisxd.ct.ws/api/movie/trending');
    const aesJs = await fetchText('https://elitisxd.ct.ws/aes.js');
    
    const matchA = pageHtml.body.match(/var a=toNumbers\("([a-f0-9]+)"\)/);
    const matchB = pageHtml.body.match(/b=toNumbers\("([a-f0-9]+)"\)/);
    const matchC = pageHtml.body.match(/c=toNumbers\("([a-f0-9]+)"\)/);
    
    const hexA = matchA[1];
    const hexB = matchB[1];
    const hexC = matchC[1];
    
    const evalCode = `
      ${aesJs.body}
      function toNumbers(d){var e=[];d.replace(/(..)/g,function(d){e.push(parseInt(d,16))});return e}
      function toHex(){for(var d=[],d=1==arguments.length&&arguments[0].constructor==Array?arguments[0]:arguments,e="",f=0;f<d.length;f++)e+=(16>d[f]?"0":"")+d[f].toString(16);return e.toLowerCase()}
      var a = toNumbers("${hexA}");
      var b = toNumbers("${hexB}");
      var c = toNumbers("${hexC}");
      var result = toHex(slowAES.decrypt(c, 2, a, b));
      result;
    `;
    
    const cookieVal = eval(evalCode);
    const headers = { 'Cookie': `__test=${cookieVal}` };
    
    // Register/Login a test user
    const rand = Math.floor(Math.random() * 100000);
    const email = `testuser_${rand}@test.com`;
    const password = 'password123';
    
    await fetchText('https://elitisxd.ct.ws/api/auth/register', {
      method: 'POST',
      headers,
      body: JSON.stringify({ username: `u_${rand}`, email, password, name: `User_${rand}` })
    });
    
    const loginRes = await fetchText('https://elitisxd.ct.ws/api/auth/login', {
      method: 'POST',
      headers,
      body: JSON.stringify({ email, password })
    });
    
    const loginData = JSON.parse(loginRes.body);
    const token = loginData.data.token;
    
    const authHeaders = {
      ...headers,
      'Authorization': `Bearer ${token}`
    };
    
    console.log('--- TEST authenticated DELETE on directories ---');
    
    console.log('DELETE /favorite/:');
    const delFav = await fetchText('https://elitisxd.ct.ws/api/favorite/', { method: 'DELETE', headers: authHeaders });
    console.log(delFav.statusCode, delFav.body);
    
    console.log('DELETE /watchlist/:');
    const delWatch = await fetchText('https://elitisxd.ct.ws/api/watchlist/', { method: 'DELETE', headers: authHeaders });
    console.log(delWatch.statusCode, delWatch.body);

    console.log('DELETE /review/:');
    const delRev = await fetchText('https://elitisxd.ct.ws/api/review/', { method: 'DELETE', headers: authHeaders });
    console.log(delRev.statusCode, delRev.body);

    console.log('DELETE /favorite/delete (with auth):');
    const delFavDel = await fetchText('https://elitisxd.ct.ws/api/favorite/delete', { method: 'DELETE', headers: authHeaders });
    console.log(delFavDel.statusCode, delFavDel.body);
    
  } catch (err) {
    console.error('Error:', err);
  }
}

run();
