using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.Authorization;
using Microsoft.EntityFrameworkCore;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Data.Db_Context_Reports;
using SistemaControlIngresos.Security;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
// Todos los endpoints exigen token; el login es la única excepción ([AllowAnonymous]).
builder.Services.AddControllers(options =>
{
    var authenticatedPolicy = new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build();
    options.Filters.Add(new AuthorizeFilter(authenticatedPolicy));
    options.Filters.Add<PermissionAuthorizationFilter>();
});
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddDbContext<AttendantDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<TypeClientCbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<ClientDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<UserDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<LogDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<IncomeDistributionDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<TypeWorkDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<ProjectDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<EarningDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<ReportsDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<ServiceDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<BidderDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<OfferTypeDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<OfferStateDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<OfferServiceDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<ContestServiceDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<OfferDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<ContestDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<ContestBidderDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<RolePermissionDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));
builder.Services.AddDbContext<SocioDbContext>(
    o => o.UseMySql(builder.Configuration.GetConnectionString("SqlServer"),
            new MySqlServerVersion(new Version(8, 0, 21))));

// Autenticación propia por token firmado + filtro de permisos por módulo.
builder.Services.AddSingleton<TokenService>();
builder.Services.AddAuthentication(TokenAuthenticationHandler.SchemeName)
    .AddScheme<AuthenticationSchemeOptions, TokenAuthenticationHandler>(
        TokenAuthenticationHandler.SchemeName, null);
builder.Services.AddScoped<PermissionAuthorizationFilter>();

builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowSpecificOrigin",
        builder => builder
            .WithOrigins("http://localhost:4200")
            .AllowAnyHeader()
            .AllowAnyMethod());
});

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
    app.UseDeveloperExceptionPage();
}

app.UseHttpsRedirection();

app.UseRouting();

app.UseCors("AllowSpecificOrigin");

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();
