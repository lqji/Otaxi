using Microsoft.AspNetCore.Components.Web;
using Microsoft.AspNetCore.Components.WebAssembly.Hosting;
using ControlTower;

var builder = WebAssemblyHostBuilder.CreateDefault(args);
builder.RootComponents.Add<App>("#app");
builder.RootComponents.Add<HeadOutlet>("head::after");

builder.Services.AddScoped(sp => new HttpClient { BaseAddress = new Uri(builder.HostEnvironment.BaseAddress) });

// Add Supabase
var url = "YOUR_SUPABASE_URL";
var key = "YOUR_SUPABASE_ANON_KEY";
var options = new Supabase.SupabaseOptions
{
    AutoRefreshToken = true,
    AutoConnectRealtime = true,
};
var supabase = new Supabase.Client(url, key, options);
await supabase.InitializeAsync();
builder.Services.AddSingleton(supabase);
builder.Services.AddRadzenComponents();

await builder.Build().RunAsync();
