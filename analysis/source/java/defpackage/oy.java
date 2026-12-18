package defpackage;

import android.app.Activity;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.IntentSender;
import android.content.ServiceConnection;
import android.os.Bundle;
import android.os.Handler;
import android.os.RemoteException;
import android.text.TextUtils;
import android.util.Log;
import com.android.vending.billing.IInAppBillingService;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import org.json.JSONException;

/* JADX INFO: loaded from: classes.dex */
public final class oy {
    public Context f;
    public IInAppBillingService g;
    public ServiceConnection h;
    public ph i;
    private int l;
    private String m;
    private String n;
    public boolean a = false;
    private String j = "IabHelper";
    public boolean b = false;
    public boolean c = false;
    boolean d = false;
    public boolean e = false;
    private String k = "";

    public oy(Context context, String str) {
        this.n = null;
        this.f = context.getApplicationContext();
        this.n = str;
        c("IAB helper created.");
    }

    public void a() {
        if (this.c) {
            throw new IllegalStateException("IabHelper was disposed of, so it cannot be used.");
        }
    }

    public final void a(Activity activity, String str, String str2, int i, ph phVar, String str3) {
        a();
        a("launchPurchaseFlow");
        b("launchPurchaseFlow");
        if (str2.equals("subs") && !this.d) {
            pk pkVar = new pk(-1009, "Subscriptions are not available.");
            b();
            if (phVar != null) {
                phVar.a(pkVar, null);
                return;
            }
            return;
        }
        try {
            c("Constructing buy intent for " + str + ", item type: " + str2);
            Bundle buyIntent = this.g.getBuyIntent(3, this.f.getPackageName(), str, str2, str3);
            int iA = a(buyIntent);
            if (iA != 0) {
                d("Unable to buy item, Error response: " + a(iA));
                b();
                pk pkVar2 = new pk(iA, "Unable to buy item");
                if (phVar != null) {
                    phVar.a(pkVar2, null);
                }
            } else {
                PendingIntent pendingIntent = (PendingIntent) buyIntent.getParcelable("BUY_INTENT");
                c("Launching buy intent for " + str + ". Request code: " + i);
                this.l = i;
                this.i = phVar;
                this.m = str2;
                IntentSender intentSender = pendingIntent.getIntentSender();
                Intent intent = new Intent();
                Integer num = 0;
                int iIntValue = num.intValue();
                Integer num2 = 0;
                int iIntValue2 = num2.intValue();
                Integer num3 = 0;
                activity.startIntentSenderForResult(intentSender, i, intent, iIntValue, iIntValue2, num3.intValue());
            }
        } catch (IntentSender.SendIntentException e) {
            d("SendIntentException while launching purchase flow for sku " + str);
            e.printStackTrace();
            b();
            pk pkVar3 = new pk(-1004, "Failed to send intent.");
            if (phVar != null) {
                phVar.a(pkVar3, null);
            }
        } catch (RemoteException e2) {
            d("RemoteException while launching purchase flow for sku " + str);
            e2.printStackTrace();
            b();
            pk pkVar4 = new pk(-1001, "Remote exception while starting purchase flow");
            if (phVar != null) {
                phVar.a(pkVar4, null);
            }
        }
    }

    public final boolean a(int i, int i2, Intent intent) {
        int iLongValue;
        if (i != this.l) {
            return false;
        }
        a();
        a("handleActivityResult");
        b();
        if (intent == null) {
            d("Null data in IAB activity result.");
            pk pkVar = new pk(-1002, "Null data in IAB result");
            if (this.i != null) {
                this.i.a(pkVar, null);
            }
            return true;
        }
        Object obj = intent.getExtras().get("RESPONSE_CODE");
        if (obj == null) {
            d("Intent with no response code, assuming OK (known issue)");
            iLongValue = 0;
        } else if (obj instanceof Integer) {
            iLongValue = ((Integer) obj).intValue();
        } else if (obj instanceof Long) {
            iLongValue = (int) ((Long) obj).longValue();
        } else {
            d("Unexpected type for intent response code.");
            d(obj.getClass().getName());
            throw new RuntimeException("Unexpected type for intent response code: " + obj.getClass().getName());
        }
        String stringExtra = intent.getStringExtra("INAPP_PURCHASE_DATA");
        String stringExtra2 = intent.getStringExtra("INAPP_DATA_SIGNATURE");
        if (i2 == -1 && iLongValue == 0) {
            c("Successful resultcode from purchase activity.");
            c("Purchase data: " + stringExtra);
            c("Data signature: " + stringExtra2);
            c("Extras: " + intent.getExtras());
            c("Expected item type: " + this.m);
            if (stringExtra == null || stringExtra2 == null) {
                d("BUG: either purchaseData or dataSignature is null.");
                c("Extras: " + intent.getExtras().toString());
                pk pkVar2 = new pk(-1008, "IAB returned null purchaseData or dataSignature");
                if (this.i != null) {
                    this.i.a(pkVar2, null);
                }
                return true;
            }
            try {
                pm pmVar = new pm(this.m, stringExtra, stringExtra2);
                String str = pmVar.d;
                if (!d.a(this.n, stringExtra, stringExtra2)) {
                    d("Purchase signature verification FAILED for sku " + str);
                    pk pkVar3 = new pk(-1003, "Signature verification failed for sku " + str);
                    if (this.i != null) {
                        this.i.a(pkVar3, pmVar);
                    }
                    return true;
                }
                c("Purchase signature successfully verified.");
                if (this.i != null) {
                    this.i.a(new pk(0, "Success"), pmVar);
                }
            } catch (JSONException e) {
                d("Failed to parse purchase data.");
                e.printStackTrace();
                pk pkVar4 = new pk(-1002, "Failed to parse purchase data.");
                if (this.i != null) {
                    this.i.a(pkVar4, null);
                }
                return true;
            }
        } else if (i2 == -1) {
            c("Result code was OK but in-app billing response was not OK: " + a(iLongValue));
            if (this.i != null) {
                this.i.a(new pk(iLongValue, "Problem purchashing item."), null);
            }
        } else if (i2 == 0) {
            c("Purchase canceled - Response: " + a(iLongValue));
            pk pkVar5 = new pk(-1005, "User canceled.");
            if (this.i != null) {
                this.i.a(pkVar5, null);
            }
        } else {
            d("Purchase failed. Result code: " + Integer.toString(i2) + ". Response: " + a(iLongValue));
            pk pkVar6 = new pk(-1006, "Unknown purchase response.");
            if (this.i != null) {
                this.i.a(pkVar6, null);
            }
        }
        return true;
    }

    public final pl a(boolean z, List list) throws ox {
        int iA;
        int iA2;
        a();
        a("queryInventory");
        try {
            pl plVar = new pl();
            int iA3 = a(plVar, "inapp");
            if (iA3 != 0) {
                throw new ox(iA3, "Error refreshing inventory (querying owned items).");
            }
            if (z && (iA2 = a("inapp", plVar, list)) != 0) {
                throw new ox(iA2, "Error refreshing inventory (querying prices of items).");
            }
            if (this.d) {
                int iA4 = a(plVar, "subs");
                if (iA4 != 0) {
                    throw new ox(iA4, "Error refreshing inventory (querying owned subscriptions).");
                }
                if (z && (iA = a("subs", plVar, list)) != 0) {
                    throw new ox(iA, "Error refreshing inventory (querying prices of subscriptions).");
                }
            }
            return plVar;
        } catch (RemoteException e) {
            throw new ox(-1001, "Remote exception while refreshing inventory.", e);
        } catch (JSONException e2) {
            throw new ox(-1002, "Error parsing JSON response while refreshing inventory.", e2);
        }
    }

    public final void a(pm pmVar, pf pfVar) {
        a();
        a("consume");
        ArrayList arrayList = new ArrayList();
        arrayList.add(pmVar);
        Handler handler = new Handler();
        b("consume");
        new Thread(new pc(this, arrayList, pfVar, handler, null)).start();
    }

    public static String a(int i) {
        String[] strArrSplit = "0:OK/1:User Canceled/2:Unknown/3:Billing Unavailable/4:Item unavailable/5:Developer Error/6:Error/7:Item Already Owned/8:Item not owned".split("/");
        String[] strArrSplit2 = "0:OK/-1001:Remote exception during initialization/-1002:Bad response received/-1003:Purchase signature verification failed/-1004:Send intent failed/-1005:User cancelled/-1006:Unknown purchase response/-1007:Missing token/-1008:Unknown error/-1009:Subscriptions not available/-1010:Invalid consumption attempt".split("/");
        if (i <= -1000) {
            int i2 = (-1000) - i;
            if (i2 >= 0 && i2 < strArrSplit2.length) {
                return strArrSplit2[i2];
            }
            return String.valueOf(String.valueOf(i)) + ":Unknown IAB Helper Error";
        }
        if (i < 0 || i >= strArrSplit.length) {
            return String.valueOf(String.valueOf(i)) + ":Unknown";
        }
        return strArrSplit[i];
    }

    public final void a(String str) {
        if (!this.b) {
            d("Illegal state for operation (" + str + "): IAB helper is not set up.");
            throw new IllegalStateException("IAB helper is not set up. Can't perform operation: " + str);
        }
    }

    private int a(Bundle bundle) {
        Object obj = bundle.get("RESPONSE_CODE");
        if (obj == null) {
            c("Bundle with null response code, assuming OK (known issue)");
            return 0;
        }
        if (obj instanceof Integer) {
            return ((Integer) obj).intValue();
        }
        if (obj instanceof Long) {
            return (int) ((Long) obj).longValue();
        }
        d("Unexpected type for bundle response code.");
        d(obj.getClass().getName());
        throw new RuntimeException("Unexpected type for bundle response code: " + obj.getClass().getName());
    }

    public final void b(String str) {
        if (this.e) {
            throw new IllegalStateException("Can't start async operation (" + str + ") because another async operation(" + this.k + ") is in progress.");
        }
        this.k = str;
        this.e = true;
        c("Starting async operation: " + str);
    }

    final void b() {
        c("Ending async operation: " + this.k);
        this.k = "";
        this.e = false;
    }

    private int a(pl plVar, String str) {
        boolean z;
        c("Querying owned items, item type: " + str);
        c("Package name: " + this.f.getPackageName());
        String str2 = null;
        boolean z2 = false;
        while (true) {
            c("Calling getPurchases with continuation token: " + str2);
            Bundle purchases = this.g.getPurchases(3, this.f.getPackageName(), str, str2);
            int iA = a(purchases);
            c("Owned items response: " + String.valueOf(iA));
            if (iA != 0) {
                c("getPurchases() failed: " + a(iA));
                return iA;
            }
            if (!purchases.containsKey("INAPP_PURCHASE_ITEM_LIST") || !purchases.containsKey("INAPP_PURCHASE_DATA_LIST") || !purchases.containsKey("INAPP_DATA_SIGNATURE_LIST")) {
                d("Bundle returned from getPurchases() doesn't contain required fields.");
                return -1002;
            }
            ArrayList<String> stringArrayList = purchases.getStringArrayList("INAPP_PURCHASE_ITEM_LIST");
            ArrayList<String> stringArrayList2 = purchases.getStringArrayList("INAPP_PURCHASE_DATA_LIST");
            ArrayList<String> stringArrayList3 = purchases.getStringArrayList("INAPP_DATA_SIGNATURE_LIST");
            int i = 0;
            boolean z3 = z2;
            while (i < stringArrayList2.size()) {
                String str3 = stringArrayList2.get(i);
                String str4 = stringArrayList3.get(i);
                String str5 = stringArrayList.get(i);
                if (d.a(this.n, str3, str4)) {
                    c("Sku is owned: " + str5);
                    pm pmVar = new pm(str, str3, str4);
                    if (TextUtils.isEmpty(pmVar.f)) {
                        e("BUG: empty/null token!");
                        c("Purchase data: " + str3);
                    }
                    plVar.b.put(pmVar.d, pmVar);
                    z = z3;
                } else {
                    e("Purchase signature verification **FAILED**. Not adding item.");
                    c("   Purchase data: " + str3);
                    c("   Signature: " + str4);
                    z = true;
                }
                i++;
                z3 = z;
            }
            String string = purchases.getString("INAPP_CONTINUATION_TOKEN");
            c("Continuation token: " + string);
            if (TextUtils.isEmpty(string)) {
                return z3 ? -1003 : 0;
            }
            str2 = string;
            z2 = z3;
        }
    }

    private int a(String str, pl plVar, List list) {
        c("Querying SKU details.");
        ArrayList<String> arrayList = new ArrayList<>();
        arrayList.addAll(plVar.a(str));
        if (list != null) {
            Iterator it = list.iterator();
            while (it.hasNext()) {
                String str2 = (String) it.next();
                if (!arrayList.contains(str2)) {
                    arrayList.add(str2);
                }
            }
        }
        if (arrayList.size() == 0) {
            c("queryPrices: nothing to do because there are no SKUs.");
            return 0;
        }
        Bundle bundle = new Bundle();
        bundle.putStringArrayList("ITEM_ID_LIST", arrayList);
        Bundle skuDetails = this.g.getSkuDetails(3, this.f.getPackageName(), str, bundle);
        if (!skuDetails.containsKey("DETAILS_LIST")) {
            int iA = a(skuDetails);
            if (iA != 0) {
                c("getSkuDetails() failed: " + a(iA));
                return iA;
            }
            d("getSkuDetails() returned a bundle with neither an error nor a detail list.");
            return -1002;
        }
        Iterator<String> it2 = skuDetails.getStringArrayList("DETAILS_LIST").iterator();
        while (it2.hasNext()) {
            pn pnVar = new pn(str, it2.next());
            c("Got sku details: " + pnVar);
            plVar.a.put(pnVar.a, pnVar);
        }
        return 0;
    }

    public final void c(String str) {
        if (this.a) {
            Log.d(this.j, str);
        }
    }

    final void d(String str) {
        Log.e(this.j, "In-app billing error: " + str);
    }

    private void e(String str) {
        Log.w(this.j, "In-app billing warning: " + str);
    }
}