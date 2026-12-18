package defpackage;

import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import com.android.volley.DefaultRetryPolicy;
import com.android.volley.RequestQueue;
import com.android.volley.Response;
import com.android.volley.toolbox.JsonObjectRequest;
import com.appsflyer.MonitorMessages;
import com.facebook.AccessToken;
import com.facebook.appevents.AppEventsConstants;
import com.facebook.internal.NativeProtocol;
import com.facebook.share.internal.ShareConstants;
import com.google.android.gms.analytics.ecommerce.ProductAction;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinTransResult;
import com.wsg.dnd.AndroidHelper;
import java.io.UnsupportedEncodingException;
import java.math.BigInteger;
import java.net.URLEncoder;
import java.util.HashMap;
import java.util.Map;
import java.util.Random;
import khandroid.ext.apache.http.impl.client.cache.CacheConfig;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class mu implements ab {
    private static final String b = mu.class.getSimpleName();
    private static mu c;
    private static RequestQueue h;
    public String a;
    private mw d;
    private String e;
    private View f;
    private Context g;
    private boolean i;
    private String j;
    private String k;

    public static mu a() {
        if (c == null) {
            synchronized (mu.class) {
                if (c == null) {
                    c = new mu();
                }
            }
        }
        return c;
    }

    public final mu a(Context context, String str, String str2) {
        this.g = context;
        this.d = mw.a().a(context);
        mx.a(context);
        h = mx.a();
        try {
            Bundle bundle = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128).metaData;
            if (bundle != null) {
                this.i = bundle.getBoolean("sandbox");
                this.j = bundle.getString("SCOIN_AGENCY_ID");
                if (this.j == null || TextUtils.isEmpty(this.j)) {
                    this.j = this.d.c();
                    if (TextUtils.isEmpty(this.j)) {
                        this.j = pp.g(context);
                    }
                }
                this.k = pp.g(context);
                if (this.i) {
                    this.e = str2;
                    this.a = "http://sandbox.graph.vtcmobile.vn";
                } else {
                    this.e = str;
                    this.a = "https://graph.vtcmobile.vn";
                }
            }
        } catch (PackageManager.NameNotFoundException e) {
            Log.e(b, "Cant load meta-data, NameNotFound: " + e.getMessage());
        } catch (NullPointerException e2) {
            Log.e(b, "Cant to load meta-data, NullPointer: " + e2.getMessage());
        }
        return this;
    }

    @Override // defpackage.ab
    public void onDownloadComplete(String str) {
    }

    @Override // defpackage.ab
    public void onDownloadError() {
    }

    public final void a(Response.Listener listener, Response.ErrorListener errorListener) {
        String str = String.format("%1$s/appconfig/default.aspx?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        map.put("client_version", pp.d(this.g));
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(cdVar);
    }

    public final void b(Response.Listener listener, Response.ErrorListener errorListener) {
        String str = String.format("%1$s/accountapi/server/check_device?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        map.put("device_id", pp.a(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(cdVar);
    }

    public final void a(String str, String str2, String str3, Response.Listener listener, Response.ErrorListener errorListener) {
        cd cdVar = new cd(1, String.format("%1$s/accountapi/server/login?api_key=%2$s", this.a, this.e), a(str2, str3), listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    private Map a(String str, String str2) {
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str)) {
            map.put("username", str);
        }
        if (!TextUtils.isEmpty(str2)) {
            map.put("password", str2);
        }
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        map.put("carrier", pp.e(this.g));
        map.put("client_version", pp.d(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        return map;
    }

    public final void a(String str, Response.Listener listener, Response.ErrorListener errorListener) {
        cd cdVar = new cd(1, String.format("%1$s/accountapi/server/fast_login.aspx?api_key=%2$s", this.a, this.e), a("", ""), listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void a(String str, String str2, String str3, String str4, String str5, String str6, String str7, Response.Listener listener, Response.ErrorListener errorListener) {
        String str8 = String.format("%1$s/accountapi/server/oauth_facebook.aspx?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str2)) {
            map.put("facebookId", str2);
        }
        if (!TextUtils.isEmpty(str3)) {
            map.put("email", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("facebookUserName", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("facebookName", str5);
        } else {
            map.put("facebookName", str4);
        }
        if (!TextUtils.isEmpty(str6)) {
            map.put("facebookGender", str6);
        }
        if (!TextUtils.isEmpty(str7)) {
            map.put("facebookToken", str7);
        }
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        map.put("carrier", pp.e(this.g));
        map.put("client_version", pp.d(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str8, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void a(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        String str6 = String.format("%1$s/accountapi/server/create_info_google?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str2)) {
            map.put("googleId", str2);
        }
        if (!TextUtils.isEmpty(str3)) {
            map.put("googleEmail", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("googleName", str4);
        }
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        map.put("carrier", pp.e(this.g));
        map.put("client_version", pp.d(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str6, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void b(String str, String str2, String str3, Response.Listener listener, Response.ErrorListener errorListener) {
        String str4 = String.format("%1$s/accountapi/server/register?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        map.put("username", str2);
        map.put("password", str3);
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str4, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void c(Response.Listener listener, Response.ErrorListener errorListener) {
        String str = String.format("%1$s/appconfig/check_version.aspx?api_key=%2$s&version_code=%3$s", this.a, this.e, Integer.valueOf(pp.c(this.g)));
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        map.put("device_os", "android");
        cd cdVar = new cd(1, str, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(cdVar);
    }

    public final void b(String str, Response.Listener listener, Response.ErrorListener errorListener) {
        String str2 = String.format("%1$s/accountapi/server/logout?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        map.put(AccessToken.USER_ID_KEY, str);
        map.put("device_id", pp.a(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str2, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(cdVar);
    }

    public final void a(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        String str3 = String.format("%1$s/accountapi/server/get_user_info.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str3, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void a(String str, String str2, String str3, String str4, Response.Listener listener, Response.ErrorListener errorListener) {
        String str5 = String.format("%1$s/accountapi/server/change_password_v2.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("old_password", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("new_password", str4);
        }
        cd cdVar = new cd(1, str5, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void c(String str, String str2, String str3, Response.Listener listener, Response.ErrorListener errorListener) {
        String str4 = String.format("%1$s/accountapi/server/change_mobile.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("mobile", str3);
        }
        cd cdVar = new cd(1, str4, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void d(String str, String str2, String str3, Response.Listener listener, Response.ErrorListener errorListener) {
        String str4 = String.format("%1$s/accountapi/server/active_mobile_v2.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("otp", str3);
        }
        cd cdVar = new cd(1, str4, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void b(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        String str6 = String.format("%1$s/accountapi/server/active_mobile_v2.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("mobile", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("keymatch", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("otp", str5);
        }
        cd cdVar = new cd(1, str6, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void c(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        String str6 = String.format("%1$s/accountapi/server/active_mobile_v2.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("old_mobile", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("passport", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("otp", str5);
        }
        cd cdVar = new cd(1, str6, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void b(String str, String str2, String str3, String str4, String str5, String str6, String str7, Response.Listener listener, Response.ErrorListener errorListener) {
        String str8 = String.format("%1$s/accountapi/server/active_mobile_v2.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("old_mobile", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("passport", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("otp", str5);
        }
        if (!TextUtils.isEmpty(str6)) {
            map.put("keymatch", str6);
        }
        if (!TextUtils.isEmpty(str7)) {
            map.put("mobile", str7);
        }
        cd cdVar = new cd(1, str8, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void d(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        String str6 = String.format("%1$s/accountapi/server/update_profile.aspx?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str2)) {
            map.put(AccessToken.USER_ID_KEY, str2);
        }
        if (!TextUtils.isEmpty(str3)) {
            map.put("username", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("password", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("email", str5);
        }
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        map.put("carrier", pp.e(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str6, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void b(String str, String str2, String str3, String str4, Response.Listener listener, Response.ErrorListener errorListener) {
        String str5 = String.format("%1$s/accountapi/server/forgot_password.aspx?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str2)) {
            map.put("username", str2);
        }
        if (!TextUtils.isEmpty(str3)) {
            map.put("password", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("otp", str4);
        }
        cd cdVar = new cd(1, str5, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void e(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        String str6 = String.format("%1$s/accountapi/server/forgot_password.aspx?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str2)) {
            map.put("username", str2);
        }
        if (!TextUtils.isEmpty(str3)) {
            map.put("password", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("otp", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("keymatch", str5);
        }
        cd cdVar = new cd(1, str6, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void b(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        cd cdVar = new cd(0, String.format("%1$s/billingapi/server/get_balance.aspx?access_token=%2$s", this.a, str2), null, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void c(String str, String str2, String str3, String str4, Response.Listener listener, Response.ErrorListener errorListener) {
        String str5 = String.format("%1$s/billingapi/server/from_scoin.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str4)) {
            map.put("amount", str4);
        }
        map.put("device_os", "android");
        map.put("device_id", pp.a(this.g));
        map.put("partner_info", str3);
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str5, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void c(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        cd cdVar = new cd(0, String.format("%1$s/billingapi/server/get_history.aspx?api_key=%2$s&access_token=%3$s", this.a, this.e, str2), null, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void d(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        cd cdVar = new cd(0, String.format("%1$s/billingapi/server/get_card_type.aspx?api_key=%2$s&access_token=%3$s", this.a, this.e, str2), null, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void a(String str, String str2, String str3, String str4, String str5, String str6, Response.Listener listener, Response.ErrorListener errorListener) {
        String str7 = String.format("%1$s/billingapi/server/from_card.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        map.put("card_type", str4);
        map.put("card_serial", str5);
        map.put("card_code", str6);
        map.put("device_os", "android");
        map.put("device_id", pp.a(this.g));
        map.put("partner_info", str3);
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str7, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void e(String str, String str2, String str3, Response.Listener listener, Response.ErrorListener errorListener) {
        String str4 = String.format("%1$s/billingapi/server/get_sms_syntax.aspx?api_key=%2$s&access_token=%3$s", this.a, this.e, str2);
        HashMap map = new HashMap();
        map.put("device_os", "android");
        map.put("partner_info", str3);
        map.put("device_id", pp.a(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str4, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public ScoinTransResult a(long j, String str, String str2) {
        String.format("%1$s/billingapi/server/from_sms.aspx?api_key=%2$s&access_token=%3$s", this.a, this.e, str);
        HashMap map = new HashMap();
        map.put("transaction_id", String.valueOf(j));
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("partner_info", str2);
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        new Random().nextInt(CacheConfig.DEFAULT_MAX_CACHE_ENTRIES);
        ScoinTransResult scoinTransResult = new ScoinTransResult();
        scoinTransResult.message = this.g.getString(R.string.maintain_error_message);
        scoinTransResult.errorCode = -12;
        scoinTransResult.transId = j;
        try {
            Thread.sleep(1000L);
            scoinTransResult.errorCode = -12;
        } catch (InterruptedException e) {
            e.printStackTrace();
            Thread.currentThread().interrupt();
            scoinTransResult.errorCode = -6;
            scoinTransResult.message = this.g.getString(R.string.maintain_error_message);
        }
        return scoinTransResult;
    }

    public final void c(String str, String str2, String str3, String str4, String str5, String str6, String str7, Response.Listener listener, Response.ErrorListener errorListener) {
        String str8 = String.format("%1$s/billingapi/server/from_inapp.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        map.put("amount", str4);
        map.put("transaction_id", str5);
        map.put("description", str6);
        map.put("device_os", "android");
        map.put("verification_info", str7);
        map.put("device_id", pp.a(this.g));
        map.put("partner_info", str3);
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str8, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void e(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        cd cdVar = new cd(0, String.format("%1$s/accountapi/server/get_device.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e), null, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final String b() {
        try {
            return String.valueOf(String.format("%1$s/oauth/authorize?client_id=%2$s&redirect_uri=", this.a, this.e)) + URLEncoder.encode(String.format("%1$s/accountapi/server/channel_login.aspx?api_key=%2$s", this.a, this.e), "UTF-8") + String.format("&agencyid=%1$s&imei=%2$s", this.j, pp.a(this.g));
        } catch (UnsupportedEncodingException e) {
            e.printStackTrace();
            return "";
        }
    }

    public final void f(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        String str3 = String.format("%1$s/accountapi/server/upload_avatar.aspx?api_key=%2$s&access_token=%3$s", this.a, this.e, str);
        HashMap map = new HashMap();
        map.put("ibase64", str2);
        cd cdVar = new cd(1, str3, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(cdVar);
    }

    public static String a(String str) {
        try {
            BigInteger bigInteger = new BigInteger(str);
            return String.valueOf(String.valueOf("http://mobile.vtc.vn/avatar/account/") + bigInteger.divide(new BigInteger("1000000")) + "/" + bigInteger.divide(new BigInteger("1000")) + "/" + bigInteger + "/") + bigInteger + ".png.200.200.cache";
        } catch (Exception e) {
            return "";
        }
    }

    public final void f(String str, String str2, String str3, Response.Listener listener, Response.ErrorListener errorListener) {
        String str4 = this.e;
        HashMap map = new HashMap();
        map.put("api_key", str4);
        map.put("name", str2);
        map.put("description", str2);
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        map.put("register_id", str);
        map.put("account_id", str3);
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, "http://apiscoin.scoin.vn/DeviceContent.aspx", map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(cdVar);
    }

    public final void g(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        String str3 = this.e;
        HashMap map = new HashMap();
        String strA = pp.a(String.valueOf(str) + str2 + str3);
        map.put(ShareConstants.WEB_DIALOG_PARAM_ID, str);
        map.put(ShareConstants.MEDIA_TYPE, str2);
        map.put("device_os", "android");
        map.put("sign", strA);
        cd cdVar = new cd(1, "http://apiscoin.scoin.vn/ReportCounter.aspx", map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(cdVar);
    }

    public final void a(String str, String str2, String str3, String str4, String str5, String str6, String str7, String str8, String str9, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/APICreateSupport.aspx", a(str2, str3, str4, str5, str6, str7, str8, str9, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        jsonObjectRequest.setTag(str);
        h.add(jsonObjectRequest);
    }

    private static JSONObject a(String str, String str2, String str3, String str4, String str5, String str6, String str7, String str8, String str9) {
        JSONObject jSONObject = new JSONObject();
        String strA = pp.a(String.valueOf(str) + str2 + str3 + str4 + str9 + str8 + "SDKandroid");
        try {
            jSONObject.put(ShareConstants.MEDIA_TYPE, str);
            jSONObject.put("email", str2);
            jSONObject.put("usermobile", str3);
            jSONObject.put(ShareConstants.WEB_DIALOG_PARAM_TITLE, str5);
            jSONObject.put("message", str6);
            jSONObject.put("attachfile", str7);
            jSONObject.put("serviceid", "");
            jSONObject.put("accountid", str4);
            jSONObject.put("servicekey", "SDK");
            jSONObject.put("apikey", str9);
            jSONObject.put("check", str8);
            jSONObject.put("deviceos", "android");
            jSONObject.put("sign", strA);
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void h(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/APIListInforEvent.aspx", a(1, 100000, str2, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        jsonObjectRequest.setTag(str);
        h.add(jsonObjectRequest);
    }

    private static JSONObject a(int i, int i2, String str, String str2) {
        JSONObject jSONObject = new JSONObject();
        String strA = pp.a(AppEventsConstants.EVENT_PARAM_VALUE_YES + str2 + 100000 + str);
        try {
            jSONObject.put("PageNumber", 1);
            jSONObject.put("PageSize", 100000);
            jSONObject.put("APIKey", str2);
            jSONObject.put("AccountId", str);
            jSONObject.put("Sign", strA);
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void g(String str, String str2, String str3, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/UpdateNotificationRead.aspx", a(str2, str3, "b41f9e5a37b3ec9a021382b36946dbec"), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        jsonObjectRequest.setTag(str);
        h.add(jsonObjectRequest);
    }

    private static JSONObject a(String str, String str2, String str3) {
        JSONObject jSONObject = new JSONObject();
        String strA = pp.a(String.valueOf(str) + str3 + str2);
        try {
            jSONObject.put("AccountId", str);
            jSONObject.put("APIKey", str3);
            jSONObject.put("RequestId", str2);
            jSONObject.put("Sign", strA);
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void i(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/ListSupportByAccount.aspx", b(1, 100000, str2, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        jsonObjectRequest.setTag(str);
        h.add(jsonObjectRequest);
    }

    private static JSONObject b(int i, int i2, String str, String str2) {
        JSONObject jSONObject = new JSONObject();
        String strA = pp.a(AppEventsConstants.EVENT_PARAM_VALUE_YES + str2 + 100000 + str);
        try {
            jSONObject.put("PageNumber", 1);
            jSONObject.put("PageSize", 100000);
            jSONObject.put("APIKey", str2);
            jSONObject.put("AccountId", str);
            jSONObject.put("Sign", strA);
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void a(String str, long j, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/DetailSupport.aspx", b(j, str2, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        jsonObjectRequest.setTag(str);
        h.add(jsonObjectRequest);
    }

    private static JSONObject b(long j, String str, String str2) {
        JSONObject jSONObject = new JSONObject();
        String strA = pp.a(String.valueOf(j) + str2 + str);
        try {
            jSONObject.put("Id", j);
            jSONObject.put("APIKey", str2);
            jSONObject.put("AccountId", str);
            jSONObject.put("Sign", strA);
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void a(String str, long j, String str2, String str3, String str4, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/SupportReply.aspx", a(j, str2, str3, str4, this.e), listener, errorListener);
        jsonObjectRequest.setTag(str);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(30000, 1, 1.0f));
        h.add(jsonObjectRequest);
    }

    private static JSONObject a(long j, String str, String str2, String str3, String str4) {
        JSONObject jSONObject = new JSONObject();
        String strA = pp.a(String.valueOf(str3) + j + str4);
        try {
            jSONObject.put("RequestId", j);
            jSONObject.put("Message", str);
            jSONObject.put("AttachFile", str2);
            jSONObject.put("APIKey", str4);
            jSONObject.put("AccountId", str3);
            jSONObject.put("Sign", strA);
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void b(String str, long j, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/SupportDelete.aspx", c(j, str2, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        jsonObjectRequest.setTag(str);
        h.add(jsonObjectRequest);
    }

    private static JSONObject c(long j, String str, String str2) {
        JSONObject jSONObject = new JSONObject();
        String strA = pp.a(String.valueOf(str) + str2 + j);
        try {
            jSONObject.put("Id", j);
            jSONObject.put("APIKey", str2);
            jSONObject.put("AccountId", str);
            jSONObject.put("Sign", strA);
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void a(String str, String str2, String str3, String str4, String str5, String str6, String str7, String str8, Boolean bool, Response.Listener listener, Response.ErrorListener errorListener) {
        String str9 = String.format("%1$s/accountapi/server/connect_facebook.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str4)) {
            map.put("facebookEmail", str4);
        }
        if (!TextUtils.isEmpty(str3)) {
            map.put("facebookId", str3);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("facebookUserName", str5);
        }
        if (!TextUtils.isEmpty(str6)) {
            map.put("facebookName", str6);
        } else {
            map.put("facebookName", str5);
        }
        if (!TextUtils.isEmpty(str7)) {
            map.put("facebookGender", str7);
        }
        if (!TextUtils.isEmpty(str8)) {
            map.put("facebookToken", str8);
        }
        if (bool.booleanValue()) {
            map.put(ShareConstants.MEDIA_TYPE, ProductAction.ACTION_REMOVE);
        }
        cd cdVar = new cd(1, str9, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void a(String str, String str2, String str3, String str4, String str5, String str6, Boolean bool, Response.Listener listener, Response.ErrorListener errorListener) {
        String str7 = String.format("%1$s/accountapi/server/connect_google.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("googleId", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("googleEmail", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("googleName", str5);
        }
        if (bool.booleanValue()) {
            map.put(ShareConstants.MEDIA_TYPE, ProductAction.ACTION_REMOVE);
        }
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        map.put("carrier", pp.e(this.g));
        map.put("client_version", pp.d(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str7, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void j(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        String str3 = String.format("%1$s/accountapi/server/get_user_info_by_name.aspx?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str2)) {
            map.put("username", str2);
        }
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str3, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void b(String str, String str2, String str3, String str4, String str5, String str6, Response.Listener listener, Response.ErrorListener errorListener) {
        String str7 = String.format("%1$s/accountapi/server/change_passport.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("passport", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("old_passport", str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("email", str5);
        }
        if (!TextUtils.isEmpty(str6)) {
            map.put("mobile", str6);
        }
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        map.put("device_os_version", ov.d);
        map.put("carrier", pp.e(this.g));
        map.put("client_version", pp.d(this.g));
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str7, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void f(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        String str6 = String.format("%1$s/accountapi/server/remove_connect_by_otp.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("otp", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put(ShareConstants.MEDIA_TYPE, str4);
        }
        if (!TextUtils.isEmpty(str5)) {
            map.put("keymatch", str5);
        }
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str6, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void d(String str, String str2, String str3, String str4, Response.Listener listener, Response.ErrorListener errorListener) {
        String str5 = String.format("%1$s/accountapi/server/remove_connect_by_otp.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("otp", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put(ShareConstants.MEDIA_TYPE, str4);
        }
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        cd cdVar = new cd(1, str5, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void k(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        String str3 = String.format("%1$s/accountapi/server/get_misscall.aspx?api_key=%2$s", this.a, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str2)) {
            map.put("mobile", str2);
        }
        cd cdVar = new cd(1, str3, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void e(String str, String str2, String str3, String str4, Response.Listener listener, Response.ErrorListener errorListener) {
        String str5 = String.format("%1$s/accountapi/server/create_profile.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(str3)) {
            map.put("username", str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("password", str4);
        }
        cd cdVar = new cd(1, str5, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void d(Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/APIGetLinkApp.aspx", c(), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(jsonObjectRequest);
    }

    private JSONObject c() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("DeviceOS", "Android");
            jSONObject.put("APIKey", this.e);
            if (!TextUtils.isEmpty(this.j)) {
                jSONObject.put("AgencyId", this.j);
            }
            if (!TextUtils.isEmpty(this.k)) {
                jSONObject.put("local_agency_id", this.k);
            }
            jSONObject.put("VersionCode", pp.c(this.g));
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void f(String str, String str2, String str3, String str4, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/Game/APIResultInvite.aspx", a(str, str2, str3, str4, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(jsonObjectRequest);
    }

    private static JSONObject a(String str, String str2, String str3, String str4, String str5) {
        JSONObject jSONObject = new JSONObject();
        try {
            if (!TextUtils.isEmpty(str)) {
                jSONObject.put("FacebookRequest", str);
            }
            if (!TextUtils.isEmpty(str2)) {
                jSONObject.put("FacebookSend", str2);
            }
            if (!TextUtils.isEmpty(str3)) {
                jSONObject.put("AccountId", str3);
            }
            if (!TextUtils.isEmpty(str4)) {
                jSONObject.put("AppId", str4);
            }
            if (!TextUtils.isEmpty(str5)) {
                jSONObject.put("APIKey", str5);
            }
            String strA = pp.a(String.valueOf(str3) + str5 + str + str2 + str4);
            if (!TextUtils.isEmpty(strA)) {
                jSONObject.put("Sign", strA);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void l(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/Game/APIGetOldFacebook.aspx", b(str, str2, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(jsonObjectRequest);
    }

    private static JSONObject b(String str, String str2, String str3) {
        JSONObject jSONObject = new JSONObject();
        try {
            if (!TextUtils.isEmpty(str)) {
                jSONObject.put("AccountId", str);
            }
            if (!TextUtils.isEmpty(str2)) {
                jSONObject.put("AppId", str2);
            }
            if (!TextUtils.isEmpty(str3)) {
                jSONObject.put("APIKey", str3);
            }
            String strA = pp.a(String.valueOf(str3) + str + str2);
            if (!TextUtils.isEmpty(strA)) {
                jSONObject.put("Sign", strA);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void c(String str, Response.Listener listener, Response.ErrorListener errorListener) {
        JsonObjectRequest jsonObjectRequest = new JsonObjectRequest(1, "http://apiscoin.scoin.vn/AppScoin/APIReceiveTaskSetup.aspx", b(str, this.e), listener, errorListener);
        jsonObjectRequest.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        h.add(jsonObjectRequest);
    }

    private JSONObject b(String str, String str2) {
        JSONObject jSONObject = new JSONObject();
        try {
            if (!TextUtils.isEmpty(str)) {
                jSONObject.put("ParamContent", str);
            }
            jSONObject.put("DeviceId", pp.a(this.g));
            if (!TextUtils.isEmpty(str2)) {
                jSONObject.put("APIKey", str2);
            }
            jSONObject.put("AgencyId", this.j);
            String strA = pp.a(String.valueOf(str2) + this.j + pp.a(this.g) + str);
            if (!TextUtils.isEmpty(strA)) {
                jSONObject.put("Sign", strA);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return jSONObject;
    }

    public final void g(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        String str6 = String.format("%1$s/accountapi/server/lock_account.aspx?access_token=%2$s&api_key=%3$s", this.a, str2, this.e);
        HashMap map = new HashMap();
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        map.put("otp", str3);
        map.put(ShareConstants.MEDIA_TYPE, str4);
        if (!TextUtils.isEmpty(str5)) {
            map.put("keymatch", str5);
        }
        cd cdVar = new cd(1, str6, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void m(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        cd cdVar = new cd(0, String.format("%1$s/billingapi/server/get_payment_rate.aspx?api_key=%2$s&payment_type=%3$s", this.a, this.e, str2), null, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(AndroidHelper.EXITGAME_DIALOG_SHOW, 1, 1.0f));
        cdVar.setTag(str);
        h.add(cdVar);
    }

    public final void n(String str, String str2, Response.Listener listener, Response.ErrorListener errorListener) {
        String str3 = String.format("%1$s/accountapi/server/upload_image.aspx?api_key=%2$s&access_token=%3$s", this.a, this.e, str);
        HashMap map = new HashMap();
        map.put("api_key", this.e);
        map.put("access_token", str);
        map.put("ibase64", str2);
        cd cdVar = new cd(1, str3, map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(30000, 1, 1.0f));
        h.add(cdVar);
    }

    public final void h(String str, String str2, String str3, String str4, String str5, Response.Listener listener, Response.ErrorListener errorListener) {
        HashMap map = new HashMap();
        map.put("api_key", this.e);
        map.put(AccessToken.USER_ID_KEY, str);
        map.put("username", str2);
        map.put("advertiser_id", str3);
        map.put("device_id", pp.a(this.g));
        map.put("device_os", "android");
        if (!TextUtils.isEmpty(this.j)) {
            map.put("agency_id", this.j);
        }
        if (!TextUtils.isEmpty(this.k)) {
            map.put("local_agency_id", this.k);
        }
        map.put(NativeProtocol.WEB_DIALOG_ACTION, str4);
        map.put(MonitorMessages.VALUE, str5);
        cd cdVar = new cd(1, "https://graph.vtcmobile.vn/facebookads/server/fb_add_advertiser_info.aspx", map, listener, errorListener);
        cdVar.setRetryPolicy(new DefaultRetryPolicy(30000, 1, 1.0f));
        h.add(cdVar);
    }

    public static void a(Object obj) {
        if (h != null) {
            h.cancelAll(obj);
        }
    }
}