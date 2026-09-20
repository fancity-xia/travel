// Budget & mileage charts for 北疆金秋自驾计划
(function() {
  var style = getComputedStyle(document.documentElement);
  var accent = style.getPropertyValue('--accent').trim();
  var accent2 = style.getPropertyValue('--accent2').trim();
  var ink = style.getPropertyValue('--ink').trim();
  var muted = style.getPropertyValue('--muted').trim();
  var rule = style.getPropertyValue('--rule').trim();
  var bg2 = style.getPropertyValue('--bg2').trim();
  var gold = style.getPropertyValue('--gold').trim();

  var labelStyle = { color: '#fff', fontSize: 12 };

  // --- Budget (horizontal bar, per-person, low-estimate of 3-person sharing) ---
  var budgetEl = document.getElementById('budget-chart');
  if (budgetEl) {
    var chart1 = echarts.init(budgetEl, null, { renderer: 'svg' });
    chart1.setOption({
      animation: false,
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, appendToBody: true,
        valueFormatter: function(v){ return v + ' 元/人(低档)'; } },
      grid: { left: 128, right: 34, top: 10, bottom: 24 },
      xAxis: { type: 'value', axisLabel: { color: muted }, axisLine: { lineStyle: { color: rule } }, splitLine: { lineStyle: { color: rule } } },
      yAxis: {
        type: 'category',
        data: ['往返机票','租车(12天)','油费+过路','住宿(12晚)','门票+区间车','餐饮(13天)','购物伴手礼','机动备用'],
        axisLabel: { color: ink, fontSize: 13 }, axisLine: { lineStyle: { color: rule } },
        axisTick: { show: false }
      },
      series: [{
        type: 'bar',
        data: [
          { value: 1800, itemStyle: { color: accent } },
          { value: 1467, itemStyle: { color: gold } },
          { value: 600, itemStyle: { color: accent2 } },
          { value: 1067, itemStyle: { color: accent + 'cc' } },
          { value: 1100, itemStyle: { color: gold + 'cc' } },
          { value: 1300, itemStyle: { color: accent2 + 'cc' } },
          { value: 167, itemStyle: { color: muted } },
          { value: 333, itemStyle: { color: muted } }
        ],
        label: { show: true, position: 'right', color: ink, fontSize: 12, formatter: '{c}' },

        barWidth: 22,
        itemStyle: { borderRadius: [0, 4, 4, 0] }
      }]
    });
    window.addEventListener('resize', function(){ chart1.resize(); });
  }

  // --- Daily mileage (bar, in km) ---
  var mileEl = document.getElementById('mileage-chart');
  if (mileEl) {
    var chart2 = echarts.init(mileEl, null, { renderer: 'svg' });
    chart2.setOption({
      animation: false,
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, appendToBody: true,
        valueFormatter: function(v){ return v === 0 ? '飞行日' : v + ' km'; } },
      grid: { left: 34, right: 20, top: 14, bottom: 28 },
      xAxis: { type: 'category', data: ['D1','D2','D3','D4','D5','D6','D7','D8','D9','D10','D11','D12','D13'],
        axisLabel: { color: muted }, axisLine: { lineStyle: { color: rule } } },
      yAxis: { type: 'value', name: 'km', nameTextStyle: { color: muted },
        axisLabel: { color: muted }, splitLine: { lineStyle: { color: rule } }, axisLine: { show: false } },
      series: [{
        type: 'bar',
        data: [
          { value: 0, itemStyle: { color: muted } },
          { value: 500, itemStyle: { color: accent } },
          { value: 385, itemStyle: { color: accent } },
          { value: 150, itemStyle: { color: accent } },
          { value: 95, itemStyle: { color: accent } },
          { value: 140, itemStyle: { color: accent } },
          { value: 430, itemStyle: { color: accent } },
          { value: 250, itemStyle: { color: gold } },
          { value: 410, itemStyle: { color: gold } },
          { value: 200, itemStyle: { color: accent2 } },
          { value: 440, itemStyle: { color: accent2 } },
          { value: 180, itemStyle: { color: accent2 } },
          { value: 0, itemStyle: { color: muted } }
        ],
        label: { show: true, position: 'top', color: ink, fontSize: 12, formatter: function(p){ return p.value === 0 ? '✈' : p.value; } },
        barWidth: 26,
        itemStyle: { borderRadius: [4, 4, 0, 0] }
      }]
    });
    window.addEventListener('resize', function(){ chart2.resize(); });
  }
})();