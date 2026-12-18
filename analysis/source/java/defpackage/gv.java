package defpackage;

import android.R;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.ContextThemeWrapper;
import android.view.View;
import android.widget.AdapterView;
import com.vtcmobile.gamesdk.models.NotificationModel;
import com.vtcmobile.gamesdk.models.QuestModel;

/* JADX INFO: loaded from: classes.dex */
final class gv implements AdapterView.OnItemClickListener {
    private /* synthetic */ gs a;

    gv(gs gsVar) {
        this.a = gsVar;
    }

    @Override // android.widget.AdapterView.OnItemClickListener
    public final void onItemClick(AdapterView adapterView, View view, int i, long j) {
        NotificationModel notificationModel = (NotificationModel) this.a.i.get(i);
        if (!notificationModel.f) {
            notificationModel.f = true;
            this.a.k.notifyDataSetChanged();
            this.a.e.g(this.a.h, this.a.c.d(), notificationModel.a, gs.e(this.a), gs.f(this.a));
        }
        ms.a("VIEW_NOTIFICATION", "CLICK", "");
        if (pp.a(this.a.q, this.a.b)) {
            Intent intent = new Intent();
            if (TextUtils.equals("NEWS", notificationModel.g)) {
                ms.a("VIEW_NEWS", "CLICK", "HAD SCOIN APP");
                intent.setComponent(new ComponentName(this.a.q, this.a.s));
                intent.putExtra("from_inapp", false);
                intent.putExtra("from_sdk_activity", this.a.b.getClass().getName());
                intent.putExtra("from_inapp_package", this.a.b.getPackageName());
                Bundle bundle = new Bundle();
                bundle.putParcelable("notification_item", notificationModel);
                intent.putExtras(bundle);
            } else {
                ms.a("DO_QUEST", "CLICK", "HAD SCOIN APP");
                intent.setComponent(new ComponentName(this.a.q, this.a.r));
                intent.putExtra("from_inapp", false);
                intent.putExtra("from_sdk_activity", this.a.b.getClass().getName());
                intent.putExtra("from_inapp_package", this.a.b.getPackageName());
                QuestModel questModel = new QuestModel();
                questModel.id = notificationModel.a;
                questModel.gameName = notificationModel.c;
                Bundle bundle2 = new Bundle();
                bundle2.putParcelable("quest_item", questModel);
                intent.putExtras(bundle2);
            }
            this.a.b.startActivity(intent);
            return;
        }
        if (pp.a("com.vtcmobile.scoin", this.a.b)) {
            Intent intent2 = new Intent();
            if (TextUtils.equals("NEWS", notificationModel.g)) {
                ms.a("VIEW_NEWS", "CLICK", "HAD SCOIN APP");
                intent2.setComponent(new ComponentName("com.vtcmobile.scoin", "com.vtcmobile.scoin.NotificationDetailActivity"));
                intent2.putExtra("from_inapp", false);
                intent2.putExtra("from_sdk_activity", this.a.b.getClass().getName());
                intent2.putExtra("from_inapp_package", this.a.b.getPackageName());
                Bundle bundle3 = new Bundle();
                bundle3.putParcelable("notification_item", notificationModel);
                intent2.putExtras(bundle3);
            } else {
                ms.a("DO_QUEST", "CLICK", "HAD SCOIN APP");
                intent2.setComponent(new ComponentName("com.vtcmobile.scoin", "com.vtcmobile.scoin.QuestDetailActivity"));
                intent2.putExtra("from_inapp", false);
                intent2.putExtra("from_sdk_activity", this.a.b.getClass().getName());
                intent2.putExtra("from_inapp_package", this.a.b.getPackageName());
                QuestModel questModel2 = new QuestModel();
                questModel2.id = notificationModel.a;
                questModel2.gameName = notificationModel.c;
                Bundle bundle4 = new Bundle();
                bundle4.putParcelable("quest_item", questModel2);
                intent2.putExtras(bundle4);
            }
            this.a.b.startActivity(intent2);
            return;
        }
        Context context = this.a.b;
        gw gwVar = new gw(this);
        gx gxVar = new gx(this);
        AlertDialog.Builder builder = new AlertDialog.Builder(new ContextThemeWrapper(context, R.style.Theme.Holo.Light));
        builder.setTitle("Thông báo");
        builder.setMessage("Bạn chưa cài app Scoin.");
        builder.setPositiveButton("Tải ứng dụng Scoin", gwVar);
        builder.setOnCancelListener(gxVar);
        try {
            if (!((Activity) context).isFinishing()) {
                builder.show();
            }
        } catch (Exception e) {
        }
    }
}