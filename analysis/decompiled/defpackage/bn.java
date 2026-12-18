package defpackage;

import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bn implements Runnable {
    private final /* synthetic */ int a;

    public bn(ScoinGameSDK scoinGameSDK, int i) {
        this.a = i;
    }

    @Override // java.lang.Runnable
    public final void run() {
        if (this.a < 9) {
            ScoinGameSDK.y.setText(String.valueOf(this.a));
        } else {
            ScoinGameSDK.y.setText("9+");
        }
        ScoinGameSDK.y.a();
    }
}