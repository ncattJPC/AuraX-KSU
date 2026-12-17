(() => {
  "use strict";

  const CLI = "sh /data/adb/modules/aura_x/scripts/cli.sh";
  const SAFE_TOKEN = /^[a-zA-Z0-9._-]+$/;

  const I18N = {
    vi: {
      tagline: "Blur & Performance Suite",
      demoBanner: "Chế độ xem trước — mở trong KernelSU Manager để áp dụng thật.",
      rebootBanner: "Cần khởi động lại để áp dụng thay đổi boot prop / overlay.",
      rebootNow: "Khởi động lại",
      statRam: "RAM",
      statCpu: "CPU Peak",
      statTemp: "Nhiệt độ",
      secProfile: "Chế độ hiệu năng",
      profPowersave: "Tiết kiệm",
      profPowersaveDesc: "Mát máy, ưu tiên pin",
      profBalanced: "Cân bằng",
      profBalancedDesc: "Mượt đẹp + bền pin",
      profPerf: "Hiệu năng",
      profPerfDesc: "Phản hồi cực nhanh",
      profGaming: "Gaming",
      profGamingDesc: "Max FPS & Wi-Fi ping thấp",
      secQuick: "Thao tác nhanh",
      actDropCache: "Dọn RAM",
      actDexopt: "Tối ưu App",
      secBlur: "Hiệu ứng Full Blur",
      optBlurMaster: "Bật Background Blur",
      optBlurMasterDesc: "Mở khóa blur toàn hệ thống (QS, thông báo, đa nhiệm)",
      optLiveBlur: "Bật Live Blur (Realtime)",
      optLiveBlurDesc: "SurfaceFlinger & SystemUI live blur (supports_background_blur, blurs_are_expensive=0, wm disable-blur 0)",
      optExpressive: "Expressive UI & Blur (A15/A16+)",
      optExpressiveDesc: "Bật is_expressive_design_enabled & flag blur shade/bouncer/all-apps (cần reboot)",
      optBlurLevel: "Mức độ Blur",
      optBlurLevelDesc: "Full đẹp nhất, Smooth cân bằng, Lite nhẹ GPU",
      optGamingBlur: "Tự tắt blur khi Gaming",
      optGamingBlurDesc: "Giảm tải GPU lúc chuyển sang profile Gaming",
      optOneUiBlur: "One UI Live Blur (3D + Partial)",
      optOneUiBlurDesc: "Patch floating_feature.xml an toàn (cần reboot)",
      optOneUiAnim: "High-End Animations",
      optOneUiAnimDesc: "Hoạt ảnh mở/đóng app mượt kiểu flagship (cần reboot)",
      optMiuiTex: "Advanced Textures (v3)",
      optMiuiTexDesc: "Bật kết cấu nâng cao & real blur HyperOS (cần reboot)",
      secMotion: "Hoạt ảnh & Hiển thị",
      optAnim: "Tốc độ hoạt ảnh",
      optAnimDesc: "0.85x mượt sang trọng, 0.5x siêu nhanh",
      optHz: "Tần số quét",
      optHzDesc: "Để Auto nếu muốn dùng theo cài đặt ROM",
      secRender: "RenderEngine & GPU",
      optRendererDesc: "Auto an toàn nhất. Nếu bootloop, module tự tắt sau 3 lần.",
      optTripleDesc: "Giảm giật khung hình khi dựng blur (cần reboot)",
      optHwOvl: "Tắt HW Overlays",
      optHwOvlDesc: "Luôn dựng bằng GPU (tốn pin hơn, mặc định tắt)",
      secKernel: "Hiệu năng & Hệ thống",
      optTouch: "Touch & UI Boost",
      optTouchDesc: "Tối ưu schedtune / uclamp cho app đang mở",
      optVm: "Smart VM & ZRAM",
      optVmDesc: "Tự cân chỉnh swappiness, page-cluster=0 theo dung lượng RAM",
      optIo: "Storage I/O Optimizer",
      optIoDesc: "Tắt iostats/add_random, chọn scheduler độ trễ thấp",
      optNet: "Tối ưu mạng (Low Latency)",
      optNetDesc: "Bật TCP FastOpen, SACK, giảm độ trễ gói tin",
      optBbrDesc: "Tự kích hoạt BBR nếu kernel hỗ trợ",
      secMaint: "Bảo trì & Tăng tốc",
      actDexoptFull: "Biên dịch App (speed-profile)",
      actDexoptDesc: "Chạy ngầm — giúp mở app & cuộn mượt hơn rõ rệt",
      actDexoptRunning: "Đang biên dịch app ở chế độ nền...",
      actDropFull: "Giải phóng RAM Cache",
      actDropDesc: "Sync dữ liệu & xóa page/dentry cache",
      actTrimFull: "Chạy Fstrim bộ nhớ",
      actTrimDesc: "Giữ tốc độ đọc/ghi eMMC & UFS ổn định",
      actApply: "Áp dụng lại toàn bộ cấu hình",
      actApplyDesc: "Đồng bộ visual, hệ thống và profile hiện tại",
      secDevice: "Thông tin thiết bị",
      secDanger: "Điều khiển nâng cao",
      actRestartUi: "Khởi động lại SystemUI",
      actRestartUiDesc: "Làm mới thanh trạng thái & blur nhanh",
      actRebuild: "Tạo lại system.prop & overlay",
      actRebuildDesc: "Tái tạo file boot từ cấu hình hiện tại",
      actReset: "Khôi phục mặc định",
      actResetDesc: "Đưa toàn bộ tùy chọn về mức Balanced + Full Blur",
      actReboot: "Khởi động lại thiết bị",
      actRebootDesc: "Áp dụng system.prop & One UI floating_feature",
      secLogs: "Nhật ký hoạt động",
      reload: "Tải lại",
      clear: "Xóa",
      navHome: "Tổng quan",
      navVisual: "Blur & UI",
      navSystem: "Hiệu năng",
      navTools: "Công cụ",
      confirmTitle: "Xác nhận",
      cancel: "Hủy",
      proceed: "Tiếp tục",
      confirmUi: "Màn hình sẽ nháy đen 1–2 giây để khởi động lại SystemUI.",
      confirmReset: "Đặt lại toàn bộ cấu hình về mặc định Balanced + Full Blur?",
      confirmReboot: "Khởi động lại điện thoại ngay bây giờ?",
      msgSaved: "Đã lưu & áp dụng",
      msgProfile: "Đã chuyển sang chế độ ",
      msgError: "Lỗi thực thi: ",
      msgCache: "Đã dọn RAM cache!",
      msgTrim: "Đã khởi chạy Fstrim!",
      msgDex: "Đã bắt đầu tối ưu app (chạy ngầm)!",
      msgDexBusy: "Tối ưu app đang chạy rồi.",
      msgApplied: "Đã áp dụng lại toàn bộ!",
      msgRebuilt: "Đã tạo lại system.prop — hãy reboot!",
      msgReset: "Đã khôi phục mặc định!",
      msgUi: "Đang khởi động lại SystemUI...",
      msgLogsCleared: "Đã xóa nhật ký"
    },
    en: {
      tagline: "Blur & Performance Suite",
      demoBanner: "Preview mode — open inside KernelSU Manager to apply.",
      rebootBanner: "Reboot required to apply boot props / overlay changes.",
      rebootNow: "Reboot",
      statRam: "RAM",
      statCpu: "CPU Peak",
      statTemp: "Temp",
      secProfile: "Performance Profile",
      profPowersave: "Powersave",
      profPowersaveDesc: "Cooler, longer battery",
      profBalanced: "Balanced",
      profBalancedDesc: "Smooth UI + great battery",
      profPerf: "Performance",
      profPerfDesc: "Snappier response",
      profGaming: "Gaming",
      profGamingDesc: "Max FPS & low-latency Wi-Fi",
      secQuick: "Quick Actions",
      actDropCache: "Drop RAM",
      actDexopt: "Optimize Apps",
      secBlur: "Full Blur Engine",
      optBlurMaster: "Enable Background Blur",
      optBlurMasterDesc: "Unlock system-wide blur (QS, notifications, recents)",
      optLiveBlur: "Enable Live Blur (Realtime)",
      optLiveBlurDesc: "SurfaceFlinger & SystemUI live blur (supports_background_blur, blurs_are_expensive=0, wm disable-blur 0)",
      optExpressive: "Expressive UI & Blur (A15/A16+)",
      optExpressiveDesc: "Enable is_expressive_design_enabled & shade/bouncer/all-apps blur flags (reboot)",
      optBlurLevel: "Blur Intensity",
      optBlurLevelDesc: "Full sharpest, Smooth balanced, Lite GPU-friendly",
      optGamingBlur: "Auto-disable blur in Gaming",
      optGamingBlurDesc: "Reduce GPU load while Gaming profile is active",
      optOneUiBlur: "One UI Live Blur (3D + Partial)",
      optOneUiBlurDesc: "Safely patches floating_feature.xml (reboot needed)",
      optOneUiAnim: "High-End Animations",
      optOneUiAnimDesc: "Flagship-style springy app transitions (reboot needed)",
      optMiuiTex: "Advanced Textures (v3)",
      optMiuiTexDesc: "Enable HyperOS advanced textures & real blur (reboot)",
      secMotion: "Motion & Display",
      optAnim: "Animation Scale",
      optAnimDesc: "0.85x silky, 0.5x ultra snappy",
      optHz: "Refresh Rate",
      optHzDesc: "Leave on Auto to follow ROM settings",
      secRender: "RenderEngine & GPU",
      optRendererDesc: "Auto is safest. Anti-bootloop disables after 3 fails.",
      optTripleDesc: "Smoother frame pacing with blur active (reboot)",
      optHwOvl: "Disable HW Overlays",
      optHwOvlDesc: "Always compose via GPU (higher drain, off by default)",
      secKernel: "Performance & System",
      optTouch: "Touch & UI Boost",
      optTouchDesc: "Tune schedtune / uclamp for foreground app",
      optVm: "Smart VM & ZRAM",
      optVmDesc: "RAM-aware swappiness & page-cluster=0",
      optIo: "Storage I/O Optimizer",
      optIoDesc: "Disable iostats/add_random, low-latency scheduler",
      optNet: "Network Low Latency",
      optNetDesc: "TCP FastOpen, SACK & reduced packet delay",
      optBbrDesc: "Enable BBR automatically when supported by kernel",
      secMaint: "Maintenance & Boost",
      actDexoptFull: "Compile Apps (speed-profile)",
      actDexoptDesc: "Runs in background — smoother launches & scrolling",
      actDexoptRunning: "Compiling apps in background...",
      actDropFull: "Drop RAM Caches",
      actDropDesc: "Sync & clear page/dentry/inode caches",
      actTrimFull: "Run Storage Fstrim",
      actTrimDesc: "Keep eMMC / UFS read & write speeds healthy",
      actApply: "Re-apply All Settings",
      actApplyDesc: "Sync visual, system, and active profile now",
      secDevice: "Device Info",
      secDanger: "Advanced Controls",
      actRestartUi: "Restart SystemUI",
      actRestartUiDesc: "Quickly refresh status bar & blur",
      actRebuild: "Rebuild system.prop & overlay",
      actRebuildDesc: "Regenerate boot files from current config",
      actReset: "Reset to Defaults",
      actResetDesc: "Restore Balanced + Full Blur defaults",
      actReboot: "Reboot Device",
      actRebootDesc: "Apply system.prop & One UI floating_feature",
      secLogs: "Activity Log",
      reload: "Reload",
      clear: "Clear",
      navHome: "Home",
      navVisual: "Blur & UI",
      navSystem: "System",
      navTools: "Tools",
      confirmTitle: "Confirm",
      cancel: "Cancel",
      proceed: "Proceed",
      confirmUi: "Screen will briefly flicker for 1–2s while SystemUI restarts.",
      confirmReset: "Reset all options back to Balanced + Full Blur defaults?",
      confirmReboot: "Reboot the device now?",
      msgSaved: "Saved & applied",
      msgProfile: "Switched profile to ",
      msgError: "Command failed: ",
      msgCache: "RAM cache dropped!",
      msgTrim: "Fstrim triggered!",
      msgDex: "App optimization started in background!",
      msgDexBusy: "App optimization is already running.",
      msgApplied: "All settings re-applied!",
      msgRebuilt: "Rebuilt system.prop — please reboot!",
      msgReset: "Reset to defaults!",
      msgUi: "Restarting SystemUI...",
      msgLogsCleared: "Logs cleared"
    }
  };

  let lang = "vi";
  try { lang = localStorage.getItem("aurax_lang") || "vi"; } catch (_) {}
  let isDemo = typeof window.ksu === "undefined" || typeof window.ksu.exec !== "function";
  let state = {
    version: "v1.0.0",
    device: {
      model: "SM-A325F (Preview)",
      brand: "samsung",
      android: "16",
      sdk: 36,
      kernel: "4.19.191-ksu",
      rom: "aosp",
      soc: "mediatek",
      socModel: "MT6769V/CU",
      gpu: "mali",
      rootMgr: "KernelSU"
    },
    telemetry: {
      ramUsed: 2840,
      ramTotal: 5720,
      swapUsed: 620,
      swapTotal: 3072,
      cpuGov: "schedutil",
      cpuFreq: 1450,
      bigFreq: 2000,
      temp: 34.2,
      battery: 78,
      sfBlur: "1",
      sfExpensive: "0",
      sysuiDisableBlur: "false",
      expressiveProp: "true",
      winBlurDisabled: "0",
      tcpCc: "bbr",
      dexRunning: 0,
      rebootNeeded: 0
    },
    config: {
      PROFILE: "balanced",
      BLUR_MASTER: 1,
      LIVE_BLUR: 1,
      EXPRESSIVE_BLUR: 1,
      BLUR_LEVEL: "full",
      ONEUI_LIVE_BLUR: 1,
      ONEUI_HIGHEND_ANIM: 1,
      MIUI_ADV_TEXTURES: 1,
      GAMING_REDUCE_BLUR: 0,
      ANIM_SCALE: "0.85",
      REFRESH_MODE: "auto",
      HWUI_RENDERER: "auto",
      TRIPLE_BUFFER: 1,
      DISABLE_HW_OVERLAYS: 0,
      VM_TUNE: 1,
      IO_TUNE: 1,
      NET_TUNE: 1,
      NET_BBR: 1,
      TOUCH_BOOST: 1
    }
  };

  const $ = (s) => document.querySelector(s);
  const $$ = (s) => Array.from(document.querySelectorAll(s));
  const t = (k) => (I18N[lang] && I18N[lang][k]) || I18N.en[k] || k;

  let cbSeq = 0;
  function execKsu(cmd) {
    return new Promise((resolve, reject) => {
      if (isDemo) {
        resolve({ errno: 0, stdout: "", stderr: "" });
        return;
      }
      const cb = `ax_cb_${Date.now()}_${++cbSeq}`;
      window[cb] = (errno, stdout, stderr) => {
        delete window[cb];
        resolve({ errno: Number(errno), stdout: String(stdout || ""), stderr: String(stderr || "") });
      };
      try {
        window.ksu.exec(cmd, "{}", cb);
      } catch (err) {
        delete window[cb];
        reject(err);
      }
    });
  }

  let toastTimer = null;
  function showToast(msg) {
    if (!isDemo && window.ksu && typeof window.ksu.toast === "function") {
      try {
        window.ksu.toast(msg);
        return;
      } catch (_) {}
    }
    const el = $("#toast");
    el.textContent = msg;
    el.classList.remove("hidden");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => el.classList.add("hidden"), 2300);
  }

  function applyI18n() {
    $$("[data-i18n]").forEach((el) => {
      el.textContent = t(el.getAttribute("data-i18n"));
    });
    $("#langBtn").textContent = lang.toUpperCase();
    document.documentElement.lang = lang;
  }

  function render() {
    const { device, telemetry, config, version } = state;

    $("#verBadge").textContent = version;
    $("#devModel").textContent = device.model;
    $("#devMeta").textContent = `Android ${device.android} • ${device.rom.toUpperCase()} • ${device.socModel || device.soc}`;

    // Blur pill
    const blurOn = Number(config.BLUR_MASTER) === 1 && config.BLUR_LEVEL !== "off" &&
      !(config.PROFILE === "gaming" && Number(config.GAMING_REDUCE_BLUR) === 1);
    const liveOn = blurOn && Number(config.LIVE_BLUR) === 1 && config.BLUR_LEVEL !== "lite";
    const pill = $("#blurPill");
    pill.classList.toggle("off", !blurOn);
    $("#blurPillText").textContent = !blurOn
      ? "BLUR OFF"
      : (liveOn ? "LIVE BLUR" : `BLUR ${String(config.BLUR_LEVEL).toUpperCase()}`);

    // Telemetry
    const pct = telemetry.ramTotal > 0 ? Math.min(100, Math.round((telemetry.ramUsed / telemetry.ramTotal) * 100)) : 0;
    $("#statRam").textContent = `${(telemetry.ramUsed / 1024).toFixed(1)} / ${(telemetry.ramTotal / 1024).toFixed(1)} GB`;
    $("#ramBar").style.width = `${pct}%`;
    $("#statCpu").textContent = telemetry.bigFreq ? `${telemetry.bigFreq} MHz` : "—";
    $("#statGov").textContent = telemetry.cpuGov;
    $("#statTemp").textContent = `${telemetry.temp}°C`;
    $("#statBatt").textContent = `${telemetry.battery}%`;
    $("#statTcp").textContent = String(telemetry.tcpCc || "cubic").toUpperCase();
    $("#statRoot").textContent = device.rootMgr;

    // Reboot banner
    $("#rebootBanner").classList.toggle("hidden", Number(telemetry.rebootNeeded) !== 1);

    // Profiles
    $$(".profile-card").forEach((btn) => {
      btn.classList.toggle("active", btn.dataset.profile === config.PROFILE);
    });

    // Switches
    $$("input.switch[data-key]").forEach((sw) => {
      sw.checked = Number(config[sw.dataset.key]) === 1;
    });

    // Segmented controls
    $$(".seg[data-key]").forEach((seg) => {
      const val = String(config[seg.dataset.key]);
      seg.querySelectorAll("button").forEach((b) => {
        b.classList.toggle("active", b.dataset.val === val);
      });
    });

    // ROM-specific cards
    const rom = device.rom;
    $("#aospCard").classList.toggle("hidden", rom !== "aosp");
    $("#oneuiCard").classList.toggle("hidden", rom !== "oneui");
    $("#miuiCard").classList.toggle("hidden", rom !== "miui" && rom !== "hyperos");

    // Dexopt state
    $("#dexDesc").textContent = Number(telemetry.dexRunning) === 1 ? t("actDexoptRunning") : t("actDexoptDesc");

    // Device KV table
    const rows = [
      ["Model", device.model],
      ["ROM", `${device.rom.toUpperCase()} (Android ${device.android} / SDK ${device.sdk})`],
      ["SoC", `${device.soc.toUpperCase()} (${device.socModel || "—"})`],
      ["GPU", device.gpu.toUpperCase()],
      ["Kernel", device.kernel],
      ["ZRAM / Swap", `${telemetry.swapUsed} / ${telemetry.swapTotal} MB`],
      ["SF Background Blur", telemetry.sfBlur === "1" ? "Supported (1)" : `Off (${telemetry.sfBlur})`],
      ["SF Blurs Expensive", telemetry.sfExpensive === "0" ? "No (0)" : telemetry.sfExpensive],
      ["SysUI disableBlur", telemetry.sysuiDisableBlur],
      ["Expressive Design Prop", telemetry.expressiveProp],
      ["Live Blur", liveOn ? "ON (Realtime)" : (blurOn ? "Static / Reduced" : "OFF")],
      ["Window Blurs", telemetry.winBlurDisabled === "0" ? "Enabled" : telemetry.winBlurDisabled],
      ["Root Manager", device.rootMgr]
    ];
    $("#deviceKv").innerHTML = rows
      .map(([k, v]) => `<div class="kv-row"><span class="kv-k">${escapeHtml(k)}</span><span class="kv-v">${escapeHtml(String(v))}</span></div>`)
      .join("");
  }

  function escapeHtml(s) {
    return s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
  }

  async function refreshStatus() {
    const btn = $("#refreshBtn");
    btn.classList.add("spinning");
    try {
      if (!isDemo) {
        const res = await execKsu(`${CLI} status`);
        if (res.errno === 0 && res.stdout.trim().startsWith("{")) {
          state = JSON.parse(res.stdout.trim());
        } else {
          showToast(t("msgError") + (res.stderr || res.errno));
        }
      }
      render();
    } catch (e) {
      showToast(t("msgError") + e.message);
    } finally {
      setTimeout(() => btn.classList.remove("spinning"), 250);
    }
  }

  async function loadLogs() {
    if (isDemo) {
      $("#logBox").textContent = "[12-17 22:25:01] [INFO] AuraX Engine preview mode\n[12-17 22:25:02] [INFO] Detected ROM=oneui SOC=mediatek GPU=mali\n[12-17 22:25:02] [INFO] Applied profile 'balanced' (blur=full)";
      return;
    }
    const res = await execKsu(`${CLI} logs 100`);
    $("#logBox").textContent = res.stdout || "(empty)";
    $("#logBox").scrollTop = $("#logBox").scrollHeight;
  }

  async function setOption(key, val) {
    if (!SAFE_TOKEN.test(String(key)) || !SAFE_TOKEN.test(String(val))) return;
    if (isDemo) {
      state.config[key] = (val === "0" || val === "1") ? Number(val) : val;
      if (["BLUR_MASTER", "LIVE_BLUR", "EXPRESSIVE_BLUR", "BLUR_LEVEL", "ONEUI_LIVE_BLUR", "ONEUI_HIGHEND_ANIM", "MIUI_ADV_TEXTURES", "HWUI_RENDERER", "TRIPLE_BUFFER"].includes(key)) {
        state.telemetry.rebootNeeded = 1;
      }
      render();
      showToast(t("msgSaved"));
      return;
    }
    const res = await execKsu(`${CLI} set ${key} ${val}`);
    if (res.errno === 0) {
      showToast(t("msgSaved"));
      await refreshStatus();
    } else {
      showToast(t("msgError") + (res.stderr || res.errno));
      await refreshStatus();
    }
  }

  async function setProfile(prof) {
    if (!SAFE_TOKEN.test(prof)) return;
    if (isDemo) {
      state.config.PROFILE = prof;
      render();
      showToast(t("msgProfile") + prof);
      return;
    }
    const res = await execKsu(`${CLI} profile ${prof}`);
    if (res.errno === 0) {
      showToast(t("msgProfile") + prof);
      await refreshStatus();
    } else {
      showToast(t("msgError") + (res.stderr || res.errno));
    }
  }

  async function runAction(act) {
    if (act === "reboot") {
      if (isDemo) { showToast("Reboot (preview)"); return; }
      await execKsu("svc power reboot || reboot");
      return;
    }
    if (!SAFE_TOKEN.test(act)) return;
    if (isDemo) {
      if (act === "reset") {
        state.config.PROFILE = "balanced";
        state.config.BLUR_MASTER = 1;
        state.config.BLUR_LEVEL = "full";
        state.config.ANIM_SCALE = "0.85";
        render();
      }
      showToast(t("msgSaved"));
      return;
    }
    const res = await execKsu(`${CLI} ${act}`);
    if (res.errno !== 0) {
      showToast(t("msgError") + (res.stderr || res.errno));
      return;
    }
    const out = res.stdout.trim();
    const map = {
      cache_dropped: "msgCache",
      fstrim_started: "msgTrim",
      dexopt_started: "msgDex",
      already_running: "msgDexBusy",
      applied: "msgApplied",
      rebuilt: "msgRebuilt",
      reset: "msgReset",
      systemui_restarted: "msgUi"
    };
    const key = out.replace(/^OK:/, "");
    showToast(t(map[key] || "msgSaved"));
    await refreshStatus();
  }

  function askConfirm(textKey, onOk) {
    $("#confirmText").textContent = t(textKey);
    const modal = $("#confirmModal");
    modal.classList.remove("hidden");
    const close = () => modal.classList.add("hidden");
    $("#confirmCancel").onclick = close;
    $("#confirmOk").onclick = () => { close(); onOk(); };
    modal.onclick = (e) => { if (e.target === modal) close(); };
  }

  function bindEvents() {
    // Tabs
    $$(".nav-item").forEach((btn) => {
      btn.addEventListener("click", () => {
        const tab = btn.dataset.tab;
        $$(".nav-item").forEach((b) => b.classList.toggle("active", b === btn));
        $$(".page").forEach((p) => p.classList.toggle("active", p.id === `page-${tab}`));
        if (tab === "tools") loadLogs();
      });
    });

    // Language toggle
    $("#langBtn").addEventListener("click", () => {
      lang = lang === "vi" ? "en" : "vi";
      try { localStorage.setItem("aurax_lang", lang); } catch (_) {}
      applyI18n();
      render();
    });

    // Refresh
    $("#refreshBtn").addEventListener("click", refreshStatus);

    // Quick toggle Live Blur from hero pill
    $("#blurPill").addEventListener("click", () => {
      const next = Number(state.config.LIVE_BLUR) === 1 && Number(state.config.BLUR_MASTER) === 1 ? "off" : "on";
      if (isDemo) {
        state.config.LIVE_BLUR = next === "on" ? 1 : 0;
        if (next === "on") {
          state.config.BLUR_MASTER = 1;
          if (state.config.BLUR_LEVEL === "off" || state.config.BLUR_LEVEL === "lite") state.config.BLUR_LEVEL = "full";
        }
        state.telemetry.rebootNeeded = 1;
        render();
        showToast(t("msgSaved"));
        return;
      }
      execKsu(`${CLI} liveblur ${next}`).then(async (res) => {
        showToast(res.errno === 0 ? t("msgSaved") : t("msgError") + (res.stderr || res.errno));
        await refreshStatus();
      });
    });

    // Reboot banner button
    $("#bannerRebootBtn").addEventListener("click", () => {
      askConfirm("confirmReboot", () => runAction("reboot"));
    });

    // Profiles
    $$(".profile-card").forEach((btn) => {
      btn.addEventListener("click", () => setProfile(btn.dataset.profile));
    });

    // Switches
    $$("input.switch[data-key]").forEach((sw) => {
      sw.addEventListener("change", () => setOption(sw.dataset.key, sw.checked ? "1" : "0"));
    });

    // Segmented controls
    $$(".seg[data-key]").forEach((seg) => {
      seg.querySelectorAll("button").forEach((btn) => {
        btn.addEventListener("click", () => setOption(seg.dataset.key, btn.dataset.val));
      });
    });

    // Action buttons
    $$("[data-action]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const act = btn.dataset.action;
        const conf = btn.dataset.confirm;
        if (conf) {
          askConfirm(conf, () => runAction(act));
        } else {
          runAction(act);
        }
      });
    });

    // Logs
    $("#reloadLogBtn").addEventListener("click", loadLogs);
    $("#clearLogBtn").addEventListener("click", async () => {
      if (!isDemo) await execKsu(`${CLI} clear_logs`);
      $("#logBox").textContent = "(empty)";
      showToast(t("msgLogsCleared"));
    });
  }

  function init() {
    if (isDemo) {
      $("#demoBanner").classList.remove("hidden");
    } else if (window.ksu && typeof window.ksu.fullScreen === "function") {
      try { window.ksu.fullScreen(true); } catch (_) {}
    }
    applyI18n();
    bindEvents();
    render();
    refreshStatus();
  }

  document.addEventListener("DOMContentLoaded", init);
})();
