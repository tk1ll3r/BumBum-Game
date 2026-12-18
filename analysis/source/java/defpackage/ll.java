package defpackage;

import android.accounts.Account;
import android.accounts.AccountManager;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.ResolveInfo;
import android.net.Uri;
import android.os.Bundle;
import android.os.Parcelable;
import android.support.v4.app.ActivityCompat;
import android.text.SpannableString;
import android.text.TextUtils;
import android.text.style.StyleSpan;
import android.util.Base64;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.Toast;
import com.android.volley.Response;
import com.android.volley.toolbox.ImageRequest;
import com.facebook.CallbackManager;
import com.facebook.FacebookSdk;
import com.facebook.login.widget.LoginButton;
import com.vtcmobile.gamesdk.AddIDActivity;
import com.vtcmobile.gamesdk.AddPhoneActivity;
import com.vtcmobile.gamesdk.AdvanceSecurityActivity;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.UpdatePassActivity;
import com.vtcmobile.gamesdk.UpdatePhoneActivity;
import com.vtcmobile.gamesdk.widgets.CircularImageView;
import com.vtcmobile.gamesdk.widgets.ScoinActionEditText;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import de.greenrobot.event.EventBus;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Iterator;

/* JADX INFO: loaded from: classes.dex */
public final class ll extends dq implements View.OnClickListener, qo {
    private static String[] G;
    private static int t = 101;
    private static int u = 102;
    private qa A;
    private CallbackManager B;
    private LoginButton C;
    private String D;
    private AccountManager E;
    private ok F;
    private ScoinActionEditText i;
    private ScoinActionEditText j;
    private ScoinActionEditText k;
    private ScoinActionEditText l;
    private ScoinActionEditText m;
    private ScoinActionEditText n;
    private ScoinTextView o;
    private ImageButton p;
    private ImageButton q;
    private CircularImageView r;
    private Uri s;
    private ps v;
    private pt w;
    private pt x;
    private pt y;
    private qb z;

    static {
        Arrays.asList("public_profile", "email");
        G = new String[]{"android.permission.GET_ACCOUNTS"};
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_user_info, viewGroup, false);
        this.i = (ScoinActionEditText) this.a.findViewById(R.id.edt_id);
        this.k = (ScoinActionEditText) this.a.findViewById(R.id.edt_phone);
        this.j = (ScoinActionEditText) this.a.findViewById(R.id.edt_password);
        this.n = (ScoinActionEditText) this.a.findViewById(R.id.edt_gg);
        this.m = (ScoinActionEditText) this.a.findViewById(R.id.edt_fb);
        this.l = (ScoinActionEditText) this.a.findViewById(R.id.edt_security);
        this.q = (ImageButton) getActivity().findViewById(R.id.btn_back);
        this.p = (ImageButton) getActivity().findViewById(R.id.btn_close);
        this.q.setVisibility(4);
        this.o = (ScoinTextView) getActivity().findViewById(R.id.txt_username);
        this.r = (CircularImageView) getActivity().findViewById(R.id.avatar);
        this.p.setOnClickListener(this);
        this.r.setOnClickListener(this);
        this.i.setListener(this);
        this.k.setListener(this);
        this.j.setListener(this);
        this.n.setListener(this);
        this.m.setListener(this);
        this.l.setListener(this);
        this.i.setFocusable(false);
        this.i.setClickable(true);
        this.k.setFocusable(false);
        this.k.setClickable(true);
        this.j.setFocusable(false);
        this.j.setClickable(true);
        this.n.setFocusable(false);
        this.n.setClickable(true);
        this.m.setFocusable(false);
        this.m.setClickable(true);
        this.l.setFocusable(false);
        this.l.setClickable(true);
        this.C = (LoginButton) this.a.findViewById(R.id.login_button);
        this.C.setFragment(this);
        this.B = CallbackManager.Factory.create();
        this.C.registerCallback(this.B, new lm(this));
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        this.E = AccountManager.get(this.b);
        ms.a("USER_INFO");
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        FacebookSdk.sdkInitialize(this.b.getApplicationContext());
    }

    @Override // defpackage.dq
    protected final void b() {
        this.v = new ps();
        this.w = new pt(this.i);
        this.w.a(new py(this.b));
        this.w.a(new pw(this.b, R.string.validator_email));
        this.x = new pt(this.k);
        this.x.a(new py(this.b));
        this.y = new pt(this.j);
        this.y.a(new py(this.b));
        this.A = new qa(this.b, R.string.validator_string_length);
        this.A.b("^.{6,16}$");
        this.y.a(this.A);
        this.z = new qb(this.b);
        this.y.a(this.z);
        c();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c() {
        a("", false);
        this.e.a(this.h, this.c.k(), new mg(this), new mh(this));
        String strA = mu.a(this.c.d());
        this.c.f(strA);
        mx.a().add(new ImageRequest(strA, new ly(this), 0, 0, null, new mf(this)));
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        Iterator it = this.v.a.iterator();
        while (it.hasNext()) {
            ((pt) ((pq) it.next())).a.setError(null);
        }
        if (id == R.id.btn_close) {
            getActivity().finish();
            return;
        }
        if (id != R.id.avatar) {
            return;
        }
        File file = new File(String.valueOf(pp.a) + "Avatar" + File.separator);
        file.mkdirs();
        this.s = Uri.fromFile(new File(file, pp.a()));
        ArrayList arrayList = new ArrayList();
        Intent intent = new Intent("android.media.action.IMAGE_CAPTURE");
        for (ResolveInfo resolveInfo : this.b.getPackageManager().queryIntentActivities(intent, 0)) {
            String str = resolveInfo.activityInfo.packageName;
            Intent intent2 = new Intent(intent);
            intent2.setComponent(new ComponentName(resolveInfo.activityInfo.packageName, resolveInfo.activityInfo.name));
            intent2.setPackage(str);
            intent2.putExtra("output", this.s);
            arrayList.add(intent2);
        }
        Intent intent3 = new Intent();
        intent3.setType("image/*");
        intent3.setAction("android.intent.action.GET_CONTENT");
        Intent intentCreateChooser = Intent.createChooser(intent3, "Select Source");
        intentCreateChooser.putExtra("android.intent.extra.INITIAL_INTENTS", (Parcelable[]) arrayList.toArray(new Parcelable[0]));
        startActivityForResult(intentCreateChooser, t);
    }

    @Override // android.support.v4.app.Fragment
    public final void onActivityResult(int i, int i2, Intent intent) {
        Uri data;
        boolean zEquals = true;
        try {
            this.B.onActivityResult(i, i2, intent);
        } catch (Exception e) {
        }
        if (i2 == -1) {
            if (i == t || i == u) {
                if (intent != null) {
                    String action = intent.getAction();
                    if (action == null) {
                        if (intent.getData() != null) {
                            zEquals = false;
                        }
                    } else {
                        zEquals = action.equals("android.media.action.IMAGE_CAPTURE");
                    }
                }
                if (zEquals) {
                    data = this.s;
                } else {
                    data = intent == null ? null : intent.getData();
                }
                if (data != null) {
                    try {
                        if (pp.a(this.b, data, 512, 512) != null) {
                            String string = Base64.encodeToString(pp.a(this.b, data, 512, 512), 2).toString();
                            a(this.b.getString(R.string.uploading), true);
                            this.e.f(this.c.k(), string, new mi(this), new ml(this));
                        } else {
                            Toast.makeText(this.b, "Có lỗi xảy ra. Vui lòng thử lại sau !", 0).show();
                        }
                    } catch (FileNotFoundException e2) {
                        e2.printStackTrace();
                    } catch (IOException e3) {
                        e3.printStackTrace();
                    }
                }
            }
        }
    }

    @Override // defpackage.qo
    public final void a(View view) {
        boolean z = false;
        int id = view.getId();
        int i = ((ScoinActionEditText) view).a;
        if (id == R.id.edt_phone) {
            if (this.F != null && !this.F.i.booleanValue()) {
                if (i == R.drawable.ic_pencil) {
                    Intent intent = new Intent(this.b, (Class<?>) UpdatePhoneActivity.class);
                    intent.putExtra("com.vtcmobile.gamesdk.user", this.F);
                    startActivity(intent);
                    return;
                } else {
                    if (i == R.drawable.ic_next) {
                        Intent intent2 = new Intent(this.b, (Class<?>) AddPhoneActivity.class);
                        intent2.putExtra("com.vtcmobile.gamesdk.update_type", oq.PROFILE);
                        startActivity(intent2);
                        return;
                    }
                    return;
                }
            }
            Toast.makeText(this.b, "Tài khoản đang bật chức năng khóa cập nhật thông tin", 0).show();
            return;
        }
        if (id == R.id.edt_password) {
            if (this.F != null && !this.F.i.booleanValue()) {
                startActivity(new Intent(this.b, (Class<?>) UpdatePassActivity.class));
                return;
            } else {
                Toast.makeText(this.b, "Tài khoản đang bật chức năng khóa cập nhật thông tin", 0).show();
                return;
            }
        }
        if (id == R.id.edt_gg) {
            if (this.F != null && !this.F.i.booleanValue()) {
                if (i != R.drawable.ic_next) {
                    if (i == R.drawable.ic_close_x) {
                        if (this.F.d != null && !TextUtils.isEmpty(this.F.d)) {
                            d.a(this.b, R.string.confirm_remove_gg_acc, new mn(this));
                            return;
                        }
                        SpannableString spannableString = new SpannableString(String.format(this.b.getString(R.string.warn_dialog_remove_openid_acc), this.F.f));
                        spannableString.setSpan(new StyleSpan(1), 64, this.F.f.length() + 64, 33);
                        spannableString.setSpan(new StyleSpan(1), this.F.f.length() + 88, this.F.f.length() + 101, 33);
                        spannableString.setSpan(new StyleSpan(1), this.F.f.length() + 105, this.F.f.length() + 121, 33);
                        d.b(this.b, "Thông báo", spannableString, new lo(this));
                        return;
                    }
                    return;
                }
                if (ActivityCompat.checkSelfPermission(getActivity(), "android.permission.GET_ACCOUNTS") != 0) {
                    requestPermissions(G, 108);
                } else {
                    z = true;
                }
                if (z) {
                    Account[] accountArrA = pp.a(this.E);
                    String[] strArrA = pp.a(accountArrA);
                    AlertDialog.Builder builder = new AlertDialog.Builder(this.b);
                    builder.setTitle(this.b.getString(R.string.title_gg_dialog));
                    builder.setItems(strArrA, new mm(this, accountArrA));
                    builder.show();
                    return;
                }
                return;
            }
            Toast.makeText(this.b, "Tài khoản đang bật chức năng khóa cập nhật thông tin", 0).show();
            return;
        }
        if (id == R.id.edt_fb) {
            if (this.F != null && !this.F.i.booleanValue()) {
                if (i == R.drawable.ic_next) {
                    try {
                        pp.b(this.b);
                        this.C.performClick();
                        return;
                    } catch (Exception e) {
                        return;
                    }
                }
                if (i == R.drawable.ic_close_x) {
                    if (this.F.d != null && !TextUtils.isEmpty(this.F.d)) {
                        d.a(this.b, R.string.confirm_remove_fb_acc, new lp(this));
                        return;
                    }
                    SpannableString spannableString2 = new SpannableString(String.format(this.b.getString(R.string.warn_dialog_remove_openid_acc), this.F.e));
                    spannableString2.setSpan(new StyleSpan(1), 64, this.F.e.length() + 64, 33);
                    spannableString2.setSpan(new StyleSpan(1), this.F.e.length() + 88, this.F.e.length() + 101, 33);
                    spannableString2.setSpan(new StyleSpan(1), this.F.e.length() + 105, this.F.e.length() + 121, 33);
                    d.b(this.b, "Thông báo", spannableString2, new lq(this));
                    return;
                }
                SpannableString spannableString3 = new SpannableString(String.format(this.b.getString(R.string.warn_dialog_remove_openid_acc), this.F.e));
                spannableString3.setSpan(new StyleSpan(1), 64, this.F.e.length() + 64, 33);
                spannableString3.setSpan(new StyleSpan(1), this.F.e.length() + 88, this.F.e.length() + 101, 33);
                spannableString3.setSpan(new StyleSpan(1), this.F.e.length() + 105, this.F.e.length() + 121, 33);
                d.b(this.b, "Thông báo", spannableString3, new lr(this));
                return;
            }
            Toast.makeText(this.b, "Tài khoản đang bật chức năng khóa cập nhật thông tin", 0).show();
            return;
        }
        if (id == R.id.edt_id) {
            if (this.F != null && !this.F.i.booleanValue()) {
                if (this.F != null && !TextUtils.isEmpty(this.F.c) && (!TextUtils.isEmpty(this.F.e) || !TextUtils.isEmpty(this.F.f))) {
                    if (i == R.drawable.ic_next) {
                        Intent intent3 = new Intent(this.b, (Class<?>) AddIDActivity.class);
                        intent3.putExtra("is_update_id", false);
                        this.b.startActivity(intent3);
                        return;
                    } else {
                        if (i == R.drawable.ic_pencil) {
                            Intent intent4 = new Intent(this.b, (Class<?>) AddIDActivity.class);
                            intent4.putExtra("is_update_id", true);
                            this.b.startActivity(intent4);
                            return;
                        }
                        return;
                    }
                }
                d.b(this.b, "Thông báo", "Cập nhật số điện thoại và tài khoản kết nối trước khi cập nhật chứng minh thư/ hộ chiếu ", new ls(this));
                return;
            }
            Toast.makeText(this.b, "Tài khoản đang bật chức năng khóa cập nhật thông tin", 0).show();
            return;
        }
        if (id == R.id.edt_security) {
            if (this.F != null && !TextUtils.isEmpty(this.F.c)) {
                if (i == R.drawable.ic_next) {
                    if (this.F != null && this.F.i.booleanValue()) {
                        d.a(this.b, "Cảnh báo", this.b.getString(R.string.confirm_unlock_acc), new lt(this));
                        return;
                    }
                    Intent intent5 = new Intent(this.b, (Class<?>) AdvanceSecurityActivity.class);
                    intent5.putExtra("is_foreigner", this.F.g);
                    intent5.putExtra("com.vtcmobile.gamesdk.user", this.F);
                    this.b.startActivity(intent5);
                    return;
                }
                return;
            }
            d.b(this.b, "Thông báo", this.b.getString(R.string.dialog_lock_acc), new lu(this));
        }
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onAttach(Activity activity) {
        super.onAttach(activity);
        EventBus.getDefault().register(this);
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onDetach() {
        EventBus.getDefault().unregister(this);
        super.onDetach();
    }

    @Override // android.support.v4.app.Fragment
    public final void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        switch (i) {
            case 108:
                if (iArr.length > 0 && iArr[0] == 0) {
                    ms.a("LOGIN_GG", "START", "");
                    Account[] accountArrA = pp.a(this.E);
                    String[] strArrA = pp.a(accountArrA);
                    AlertDialog.Builder builder = new AlertDialog.Builder(this.b);
                    builder.setTitle(this.b.getString(R.string.title_gg_dialog));
                    builder.setItems(strArrA, new mc(this, accountArrA));
                    builder.show();
                } else {
                    d.a(getActivity(), "Thông báo", "Xin vui lòng cấp quyền cho ứng dụng", new md(this));
                }
                break;
        }
    }

    public final void onEventMainThread(nb nbVar) {
        c();
    }

    static /* synthetic */ Response.Listener a(ll llVar, Boolean bool) {
        return new lx(llVar, bool);
    }

    static /* synthetic */ Response.ErrorListener b(ll llVar) {
        return new lz(llVar);
    }

    static /* synthetic */ Response.Listener c(ll llVar) {
        return new lv(llVar);
    }

    static /* synthetic */ Response.ErrorListener d(ll llVar) {
        return new lw(llVar);
    }

    static /* synthetic */ Response.Listener a(ll llVar, String str, Boolean bool) {
        return new ma(llVar, bool);
    }

    static /* synthetic */ Response.ErrorListener p(ll llVar) {
        return new mb(llVar);
    }
}