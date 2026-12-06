import { W as WebPlugin, a as WebViewNameEnum } from "./index-Ccq9ux1Q.js";
class scannerWeb extends WebPlugin {
  async device_id() {
    return { device_id: "" };
  }
  async info() {
    return { model: "", brand: "", cpu: "", webViewName: WebViewNameEnum.unknown };
  }
  async start() {
    return { message: "", mode: "soft" };
  }
  async stop() {
    return { message: "" };
  }
  async barcode() {
    return { barcode: "", status: "" };
  }
  async version() {
    return { version: "" };
  }
  async getBarcodeDebug() {
    return {
      message: "Indent?;asdasdasd328472384adasdasd;;;asdasd;a;adw",
      status: "OK"
    };
  }
}
export {
  scannerWeb
};
