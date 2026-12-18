package defpackage;

import android.content.ComponentName;
import android.content.ServiceConnection;
import android.os.IBinder;
import android.os.RemoteException;
import com.android.vending.billing.IInAppBillingService;

/* JADX INFO: loaded from: classes.dex */
public final class oz implements ServiceConnection {
    private /* synthetic */ oy a;
    private final /* synthetic */ pi b;

    public oz(oy oyVar, pi piVar) {
        this.a = oyVar;
        this.b = piVar;
    }

    @Override // android.content.ServiceConnection
    public final void onServiceDisconnected(ComponentName componentName) {
        this.a.c("Billing service disconnected.");
        this.a.g = null;
    }

    @Override // android.content.ServiceConnection
    public final void onServiceConnected(ComponentName componentName, IBinder iBinder) {
        if (!this.a.c) {
            this.a.c("Billing service connected.");
            this.a.g = IInAppBillingService.Stub.asInterface(iBinder);
            String packageName = this.a.f.getPackageName();
            try {
                this.a.c("Checking for in-app billing 3 support.");
                int iIsBillingSupported = this.a.g.isBillingSupported(3, packageName, "inapp");
                if (iIsBillingSupported != 0) {
                    if (this.b != null) {
                        this.b.a(new pk(iIsBillingSupported, "Error checking for billing v3 support."));
                    }
                    this.a.d = false;
                    return;
                }
                this.a.c("In-app billing version 3 supported for " + packageName);
                int iIsBillingSupported2 = this.a.g.isBillingSupported(3, packageName, "subs");
                if (iIsBillingSupported2 == 0) {
                    this.a.c("Subscriptions AVAILABLE.");
                    this.a.d = true;
                } else {
                    this.a.c("Subscriptions NOT AVAILABLE. Response: " + iIsBillingSupported2);
                }
                this.a.b = true;
                if (this.b != null) {
                    this.b.a(new pk(0, "Setup successful."));
                }
            } catch (RemoteException e) {
                if (this.b != null) {
                    this.b.a(new pk(-1001, "RemoteException while setting up in-app billing."));
                }
                e.printStackTrace();
            }
        }
    }
}