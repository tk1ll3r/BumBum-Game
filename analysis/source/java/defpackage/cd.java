package defpackage;

import android.util.Log;
import com.android.volley.DefaultRetryPolicy;
import com.android.volley.NetworkResponse;
import com.android.volley.ParseError;
import com.android.volley.Request;
import com.android.volley.Response;
import com.android.volley.toolbox.HttpHeaderParser;
import com.wsg.dnd.AndroidHelper;
import java.io.UnsupportedEncodingException;
import java.util.HashMap;
import java.util.Map;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class cd extends Request {
    private static final String a = cd.class.getSimpleName();
    private Map b;
    private Response.Listener c;

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.android.volley.Request
    public /* synthetic */ void deliverResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        if (this.c != null) {
            this.c.onResponse(jSONObject);
        }
    }

    public cd(int i, String str, Map map, Response.Listener listener, Response.ErrorListener errorListener) {
        super(i, str, errorListener);
        this.b = map;
        this.c = listener;
        setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.android.volley.Request
    public Response parseNetworkResponse(NetworkResponse networkResponse) {
        try {
            if (networkResponse.data.length > 10000) {
                setShouldCache(false);
            }
            Log.v(a, "HTTP STATUS CODE: " + networkResponse.statusCode);
            new String(networkResponse.data, "UTF-8");
            return Response.success(new JSONObject(new String(networkResponse.data, HttpHeaderParser.parseCharset(networkResponse.headers))), HttpHeaderParser.parseCacheHeaders(networkResponse));
        } catch (UnsupportedEncodingException e) {
            return Response.error(new ParseError(e));
        } catch (JSONException e2) {
            return Response.error(new ParseError(e2));
        }
    }

    @Override // com.android.volley.Request
    public Map getParams() {
        return this.b;
    }

    @Override // com.android.volley.Request
    public Map getHeaders() {
        HashMap map = new HashMap();
        map.put("User-agent", "ScoinAndroidGameSDK");
        return map;
    }
}