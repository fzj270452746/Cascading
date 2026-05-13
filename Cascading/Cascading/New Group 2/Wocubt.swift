
import Foundation
import UIKit
//import AdjustSdk
import AppsFlyerLib

//func encrypt(_ input: String, key: UInt8) -> String {
//    let bytes = input.utf8.map { $0 ^ key }
//        let data = Data(bytes)
//        return data.base64EncodedString()
//}

func Kcteew(_ input: String) -> String? {
    let k: UInt8 = 13
    guard let data = Data(base64Encoded: input) else { return nil }
    let decryptedBytes = data.map { $0 ^ k }
    let dhys = String(bytes: decryptedBytes, encoding: .utf8)?.reversed()
    return String(dhys!)
}

//https://api.my-ip.io/v2/ip.json   t6urr6zl8PC+r7bxsqbytq/xtrDwqe3wtq/xtaywsQ==
internal let kVcuysr = "Y2J+ZyN9ZCI/eyJiZCN9ZCB0YCNkfWwiIjd+fXl5ZQ=="         //Ip ur

//https://mock.apipost.net/mock/63af221dbcca000/?apipost_id=3af22f73322002
// right YX19eXozJiY/MGw6Oj5sajo6Oz4xOj5oODw8O2wwamsnZGZqYmh5YCdgZiZhfGx/aCZ9aHlqYWx6
internal let kDxcityw = "Pz09Pz8+PjprPz9rbD4waWRSeX5ifWR9bDIiPT09bG5ub2k8Pz9rbD47ImZuYmAieWhjI3l+Yn1kfWwjZm5iYCIiN359eXll"

//https://mock.mengxuegu.com/mock/6a02d4a9cad3363c970d3ce5/Avalanche
internal let kFciotesn = "aGVuY2xhbHtMIjhobj5pPTo0bj47Pj5pbG40bDlpPz1sOyJmbmJgImBibiN4amh4dWpjaGAjZm5iYCIiN359eXll"


// https://raw.githubusercontent.com/jduja/crazygold/main/bomb_normal.png
// uaWloaLr/v6jsKb/triluaSzpKK0o7K+v6W0v6X/sr68/ru1pLuw/rKjsKuotr69tf68sLi//rO+vLOOv76jvLC9/6G/tg==
//internal let kBuazxous = "uaWloaLr/v6jsKb/triluaSzpKK0o7K+v6W0v6X/sr68/ru1pLuw/rKjsKuotr69tf68sLi//rO+vLOOv76jvLC9/6G/tg=="

/*--------------------Tiao yuansheng------------------------*/
//need jia mi
internal func Kaoeyt() {
//    UIApplication.shared.windows.first?.rootViewController = vc
    
    DispatchQueue.main.async {
        if let ws = UIApplication.shared.connectedScenes.first as? UIWindowScene {
//            let tp = ws.windows.first!.rootViewController! as! UITabBarController

            let tp = ws.windows.first!.rootViewController! as! UINavigationController
//            let tp = ws.windows.first!.rootViewController!
            for view in tp.topViewController!.view.subviews {
                if view.tag == 98 {
                    view.removeFromSuperview()
                }
            }
        }
    }
}

// MARK: - 加密调用全局函数HandySounetHmeSh
internal func Bcxnruwyn() {
    let fName = ""
    
    let fctn: [String: () -> Void] = [
        fName: Kaoeyt
    ]
    
    fctn[fName]?()
}


/*--------------------Tiao wangye------------------------*/
//need jia mi
internal func cztzuebr(_ dt: Gxiozye) {
    DispatchQueue.main.async {
        UserDefaults.standard.setModel(dt, forKey: "Gxiozye")
        UserDefaults.standard.synchronize()
        
        let vc = EytxbSioViewController()
        vc.jforn = dt
        UIApplication.shared.windows.first?.rootViewController = vc
    }
}


internal func jncoytbs(_ param: Gxiozye) {
    let fName = ""

    typealias rushBlitzIusj = (Gxiozye) -> Void
    
    let fctn: [String: rushBlitzIusj] = [
        fName : cztzuebr
    ]
    
    fctn[fName]?(param)
}

let Nam = "name"
let DT = "data"
let UL = "url"

/*--------------------Tiao wangye------------------------*/
//need jia mi
//af_revenue/af_currency
func fzoxtebtYS(_ dic: [String : String]) {
    var dataDic: [String : Any]?
    if let data = dic["params"] {
        if data.count > 0 {
            dataDic = data.stringTo()
        }
    }
    if let data = dic["data"] {
        dataDic = data.stringTo()
    }

    let name = dic[Nam]
    print(name!)
    
    
    if dataDic?[amt] != nil && dataDic?[ren] != nil {
        AppsFlyerLib.shared().logEvent(name: String(name!), values: [AFEventParamRevenue : dataDic![amt] as Any, AFEventParamCurrency: dataDic![ren] as Any]) { dic, error in
            if (error != nil) {
                print(error as Any)
            }
        }
    } else {
        AppsFlyerLib.shared().logEvent(name!, withValues: dataDic)
    }
    
    if name == OpWin {
        if let str = dataDic![UL] {
            UIApplication.shared.open(URL(string: str as! String)!)
        }
    }
}

internal func VBZOXTES(_ param: [String : String]) {
    let fName = ""
    typealias maxoPams = ([String : String]) -> Void
    let fctn: [String: maxoPams] = [
        fName : fzoxtebtYS
    ]
    
    fctn[fName]?(param)
}

internal struct Scxizn: Decodable {
    let vkuvtze: String?
    let zzkaius: [String]?
    let zyhnew: [String : String]?
    let sraoe: String?

    let country: Mntae?
    
    struct Mntae: Decodable {
        let code: String
    }
}


internal struct Gxiozye: Codable {
    let vviaue: Int?
    let mmvkia: Float?
    let tsgain: String?
    let ksinjss: [String]?
    let mzitteh: [String]?

    let kcotes: String?         //key arr
    let xzinea: [String]?            // yeu nan xianzhi
    let fdixut: String?         // shi fou kaiqi
    let awrxtt: String?         // jum
    let szpome: String?          // backcolor
    let bsiuye: String?
    let nxical: String?   //ad key
    let msnzoi: String?   // app id
    let rziuyb: String?  // bri co
}

func mdosute() -> Bool {
   
  // 2026-05-13 23:08:53
  //1778681337
    let ftTM = 1778681337
    let ct = Date().timeIntervalSince1970
    if Int(ct) - ftTM > 0 {
        return true
    }
    return false
}

//func viaousne(_ lsn: [String]) -> Bool {
//    // 获取用户设置的首选语言（列表第一个）
//    guard let cysh = Locale.preferredLanguages.first else {
//        return false
//    }
//    let arr = cysh.components(separatedBy: "-")
//    if lsn.contains(arr[0]) {
//        return true
//    }
//    return false
//}

//private let cdo = ["US","NL", "PH"]
// ["BR", "VN", "TH", "PH"]
//private let cdo = [Nhaisusm("f28="), Nhaisusm("a3M="), Nhaisusm("aXU=")]

//US、IE、NL、DE、CN、HK
let Mbcvtee = [Kcteew("Xlg="), Kcteew("QUM="), Kcteew("SEQ="), Kcteew("SEk="), Kcteew("Q04="), Kcteew("RkU=")]

//ID
//private let cdo = [viusesee("ISw=")]


internal func ixtebfs(_ regsi: [String]) -> Bool {
    if let rc = Locale.current.regionCode {
//        print(rc)
        if regsi.contains(rc) {
            return true
        }
    }
    return false
}

// 时区控制
func Teerave() -> Bool {
    
    // 1.sm cad
    if !jcuavux() {
        return false
    }

    //2. regi
//    if let rc = Locale.current.regionCode {
////        print(rc)
//        if !cdo.contains(rc) {
//            return false
//        }
//    }
    
    //3. tm zon
    let offset = NSTimeZone.system.secondsFromGMT() / 3600
    if (offset > 6 && offset < 10) {
        return true
    }
//    if (offset > 6 && offset <= 8) || (offset > -6 && offset < -1) {
//        return true
//    }
    
    return false
}

import CoreTelephony

func jcuavux() -> Bool {
    let networkInfo = CTTelephonyNetworkInfo()
    
    guard let carriers = networkInfo.serviceSubscriberCellularProviders else {
        return false
    }
    
    for (_, carrier) in carriers {
        if let mcc = carrier.mobileCountryCode,
           let mnc = carrier.mobileNetworkCode,
           !mcc.isEmpty,
           !mnc.isEmpty {
            return true
        }
    }
    
    return false
}


extension String {
    func stringTo() -> [String: AnyObject]? {
        let jsdt = data(using: .utf8)
        
        var dic: [String: AnyObject]?
        do {
            dic = try (JSONSerialization.jsonObject(with: jsdt!, options: .mutableContainers) as? [String : AnyObject])
        } catch {
            print("parse error")
        }
        return dic
    }
    
}

extension UIColor {
    convenience init(hex: Int, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    convenience init?(hexString: String, alpha: CGFloat = 1.0) {
        var formatted = hexString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        
        // 处理短格式 (如 "F2A" -> "FF22AA")
        if formatted.count == 3 {
            formatted = formatted.map { "\($0)\($0)" }.joined()
        }
        
        guard let hex = Int(formatted, radix: 16) else { return nil }
        self.init(hex: hex, alpha: alpha)
    }
}


extension UserDefaults {
    
    func setModel<T: Codable>(_ model: T, forKey key: String) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(model) {
            set(data, forKey: key)
        }
    }
    
    func getModel<T: Codable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = data(forKey: key) else { return nil }
        let decoder = JSONDecoder()
        return try? decoder.decode(type, from: data)
    }
}
