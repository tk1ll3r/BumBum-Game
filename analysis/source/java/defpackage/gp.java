package defpackage;

import android.content.Intent;
import android.view.View;
import android.widget.AdapterView;
import com.vtcmobile.gamesdk.ListSupportChatActivity;

/* JADX INFO: loaded from: classes.dex */
final class gp implements AdapterView.OnItemClickListener {
    private /* synthetic */ gl a;

    gp(gl glVar) {
        this.a = glVar;
    }

    @Override // android.widget.AdapterView.OnItemClickListener
    public final void onItemClick(AdapterView adapterView, View view, int i, long j) {
        om omVar = (om) this.a.i.get(i);
        Intent intent = new Intent(this.a.b, (Class<?>) ListSupportChatActivity.class);
        intent.putExtra("chat_id", omVar.a);
        this.a.b.startActivity(intent);
    }
}