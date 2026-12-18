package defpackage;

import com.android.volley.Response;
import com.appsflyer.MonitorMessages;
import com.facebook.internal.NativeProtocol;
import com.vtcmobile.gamesdk.callback.TransactionStatusCallback;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import com.vtcmobile.gamesdk.models.ScoinTransResult;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class an implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ TransactionStatusCallback b;

    public an(ScoinGameSDK scoinGameSDK, TransactionStatusCallback transactionStatusCallback) {
        this.a = scoinGameSDK;
        this.b = transactionStatusCallback;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt(NativeProtocol.BRIDGE_ARG_ERROR_CODE);
            if (!z || i != 0) {
                String string = jSONObject.has("message") ? jSONObject.getString("message") : "";
                this.b.onTransactionError(string);
                ms.a("PAYMENT_SCOIN", MonitorMessages.ERROR, string);
            } else {
                ms.a("PAYMENT_SCOIN", "SUCCESS", "");
                ScoinTransResult scoinTransResultDeserialize = ScoinTransResult.deserialize(jSONObject);
                if (scoinTransResultDeserialize != null) {
                    this.b.onTransactionSuccess(scoinTransResultDeserialize);
                }
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}